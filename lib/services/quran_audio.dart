import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Reciters hosted on everyayah.com. Bitrates picked for small size + clarity.
enum Reciter { alafasy, husary, minshawy }

extension ReciterMeta on Reciter {
  String get dir => switch (this) {
        Reciter.alafasy => 'Alafasy_128kbps',
        Reciter.husary => 'Husary_128kbps',
        Reciter.minshawy => 'Minshawy_Murattal_128kbps',
      };

  String get label => switch (this) {
        Reciter.alafasy => 'Mishary Alafasy',
        Reciter.husary => 'Mahmud Al-Husary',
        Reciter.minshawy => 'Muhammad Al-Minshawy',
      };

  String get short => switch (this) {
        Reciter.alafasy => 'Alafasy',
        Reciter.husary => 'Husary',
        Reciter.minshawy => 'Minshawy',
      };
}

/// Allowed repeat counts per ayat for hafalan mode.
const List<int> kRepeatChoices = [1, 3, 5, 10];

String _pad3(int n) => n.toString().padLeft(3, '0');

/// Build the everyayah.com URL for a given surah + ayat.
String ayatAudioUrl(Reciter r, int surah, int ayat) =>
    'https://everyayah.com/data/${r.dir}/${_pad3(surah)}${_pad3(ayat)}.mp3';

class AudioController extends ChangeNotifier {
  AudioController() {
    _player.playerStateStream.listen(_onPlayerState);
    _player.positionStream.listen(_onPosition);
    _player.durationStream.listen(_onDuration);
    _loadPrefs();
  }

  static const _kReciter = 'audio_reciter';
  static const _kRepeat = 'audio_repeat';
  static const _audioDirName = 'quran_audio';

  final AudioPlayer _player = AudioPlayer();
  final HttpClient _http = HttpClient()..connectionTimeout = const Duration(seconds: 10);
  Directory? _cacheRoot;
  final Set<String> _downloading = {}; // keys of in-flight bg downloads

  Reciter _reciter = Reciter.alafasy;
  int _repeatCount = 1;
  int _currentRepeat = 0;
  int? _surah;
  int? _ayat;
  int? _continueUntilAyat;
  bool _isPlaying = false;
  bool _isLoading = false;
  Duration _position = Duration.zero;
  Duration? _duration;
  double _speed = 1.0;
  bool _advancing = false;

  Reciter get reciter => _reciter;
  int get repeatCount => _repeatCount;
  int get currentRepeat => _currentRepeat + 1;
  int? get currentSurah => _surah;
  int? get currentAyat => _ayat;
  bool get isPlaying => _isPlaying;
  bool get isLoading => _isLoading;
  Duration get position => _position;
  Duration? get duration => _duration;
  double get speed => _speed;

  bool isPlayingAyat(int surah, int ayat) =>
      _isPlaying && _surah == surah && _ayat == ayat;

  bool isLoadingAyat(int surah, int ayat) =>
      _isLoading && _surah == surah && _ayat == ayat;

  double get progress {
    final d = _duration;
    if (d == null || d.inMilliseconds == 0) return 0;
    return (_position.inMilliseconds / d.inMilliseconds).clamp(0.0, 1.0);
  }

  Future<void> _loadPrefs() async {
    final p = await SharedPreferences.getInstance();
    final r = p.getInt(_kReciter);
    if (r != null && r >= 0 && r < Reciter.values.length) {
      _reciter = Reciter.values[r];
    }
    final rep = p.getInt(_kRepeat);
    if (rep != null && kRepeatChoices.contains(rep)) {
      _repeatCount = rep;
    }
    notifyListeners();
  }

  // --- Reciter / speed / repeat -------------------------------------------

  Future<void> setReciter(Reciter r) async {
    if (_reciter == r) return;
    _reciter = r;
    notifyListeners();
    final p = await SharedPreferences.getInstance();
    await p.setInt(_kReciter, r.index);
    if (_surah != null && _ayat != null) {
      final s = _surah!, a = _ayat!, untilA = _continueUntilAyat;
      final wasPlaying = _isPlaying;
      await stop();
      if (wasPlaying) {
        await playAyat(s, a, continueUntilAyat: untilA);
      }
    }
  }

  Future<void> setRepeatCount(int n) async {
    if (!kRepeatChoices.contains(n) || _repeatCount == n) return;
    _repeatCount = n;
    notifyListeners();
    final p = await SharedPreferences.getInstance();
    await p.setInt(_kRepeat, n);
  }

  Future<void> setSpeed(double s) async {
    _speed = s;
    await _player.setSpeed(s);
    notifyListeners();
  }

  // --- File-based cache ---------------------------------------------------

  Future<Directory> _root() async {
    if (_cacheRoot != null) return _cacheRoot!;
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory('${docs.path}/$_audioDirName');
    if (!await dir.exists()) await dir.create(recursive: true);
    _cacheRoot = dir;
    return dir;
  }

  Future<File> _fileFor(Reciter r, int surah, int ayat) async {
    final root = await _root();
    return File('${root.path}/${r.dir}/${_pad3(surah)}${_pad3(ayat)}.mp3');
  }

  /// True if the MP3 for this ayat is already on disk for the current reciter.
  Future<bool> isCached(int surah, int ayat) async {
    final f = await _fileFor(_reciter, surah, ayat);
    return f.exists();
  }

  /// Download a single ayat to disk (idempotent — skips if already present).
  /// Writes to {target}.tmp first then renames so we never leave half-files.
  Future<void> _downloadAyat(Reciter r, int surah, int ayat) async {
    final key = '${r.dir}/${surah}_$ayat';
    if (_downloading.contains(key)) return;
    _downloading.add(key);
    try {
      final file = await _fileFor(r, surah, ayat);
      if (await file.exists()) return;
      await file.parent.create(recursive: true);
      final tmp = File('${file.path}.tmp');
      final req = await _http.getUrl(Uri.parse(ayatAudioUrl(r, surah, ayat)));
      final resp = await req.close();
      if (resp.statusCode != 200) {
        throw HttpException('HTTP ${resp.statusCode}', uri: req.uri);
      }
      final sink = tmp.openWrite();
      await resp.pipe(sink);
      if (await tmp.length() > 0) {
        await tmp.rename(file.path);
      } else {
        if (await tmp.exists()) await tmp.delete();
      }
    } finally {
      _downloading.remove(key);
    }
  }

  /// Batch download every ayat in [ayatNos] for a surah. Reports progress as
  /// (done, total). Skips already-cached entries instantly.
  Future<void> downloadSurah(
    int surah,
    List<int> ayatNos, {
    void Function(int done, int total)? onProgress,
  }) async {
    var done = 0;
    var failures = 0;
    onProgress?.call(done, ayatNos.length);
    for (final a in ayatNos) {
      try {
        await _downloadAyat(_reciter, surah, a);
      } catch (_) {
        failures++;
      }
      done++;
      onProgress?.call(done, ayatNos.length);
    }
    notifyListeners();
    // Surface a failure if everything failed (likely offline).
    if (failures == ayatNos.length && ayatNos.isNotEmpty) {
      throw const SocketException('Semua unduhan gagal');
    }
  }

  /// How many ayat in this list are already cached for the current reciter.
  Future<int> cachedCount(int surah, List<int> ayatNos) async {
    var n = 0;
    for (final a in ayatNos) {
      if (await isCached(surah, a)) n++;
    }
    return n;
  }

  /// Remove every cached ayat for the given surah on the current reciter.
  Future<void> deleteSurahCache(int surah, List<int> ayatNos) async {
    for (final a in ayatNos) {
      final f = await _fileFor(_reciter, surah, a);
      if (await f.exists()) await f.delete();
    }
    notifyListeners();
  }

  // --- Playback -----------------------------------------------------------

  /// Plays a single ayat. If [continueUntilAyat] is provided, subsequent
  /// ayat are auto-advanced up to (and including) that ayat number.
  /// Each ayat is repeated [repeatCount] times before advancing.
  Future<void> playAyat(int surah, int ayat, {int? continueUntilAyat}) async {
    _currentRepeat = 0;
    _continueUntilAyat = continueUntilAyat;
    await _loadAndPlay(surah, ayat);
  }

  Future<void> _loadAndPlay(int surah, int ayat) async {
    _surah = surah;
    _ayat = ayat;
    _position = Duration.zero;
    _duration = null;
    _isLoading = true;
    notifyListeners();
    try {
      final file = await _fileFor(_reciter, surah, ayat);
      if (await file.exists()) {
        await _player.setFilePath(file.path);
      } else {
        // Stream from network; kick off background save for next-time fast play.
        await _player.setUrl(ayatAudioUrl(_reciter, surah, ayat));
        unawaited(_safeBgDownload(_reciter, surah, ayat));
      }
      await _player.setSpeed(_speed);
      await _player.play();
      // Pre-warm the next ayat in the background so transitions feel instant.
      unawaited(_safeBgDownload(_reciter, surah, ayat + 1));
    } catch (e) {
      _isLoading = false;
      _isPlaying = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> _safeBgDownload(Reciter r, int s, int a) async {
    try {
      await _downloadAyat(r, s, a);
    } catch (_) {/* best effort */}
  }

  Future<void> pause() async {
    await _player.pause();
  }

  Future<void> resume() async {
    await _player.play();
  }

  Future<void> stop() async {
    _continueUntilAyat = null;
    _currentRepeat = 0;
    await _player.stop();
    _surah = null;
    _ayat = null;
    _isPlaying = false;
    _isLoading = false;
    _position = Duration.zero;
    _duration = null;
    notifyListeners();
  }

  void _onPlayerState(PlayerState s) {
    final wasPlaying = _isPlaying;
    final wasLoading = _isLoading;
    _isPlaying = s.playing && s.processingState != ProcessingState.completed;
    _isLoading = s.processingState == ProcessingState.loading ||
        s.processingState == ProcessingState.buffering;
    if (wasPlaying != _isPlaying || wasLoading != _isLoading) {
      notifyListeners();
    }

    if (s.processingState == ProcessingState.completed && !_advancing) {
      _advancing = true;
      _onAyatCompleted().whenComplete(() => _advancing = false);
    }
  }

  Future<void> _onAyatCompleted() async {
    final s = _surah;
    final a = _ayat;
    if (s == null || a == null) return;

    if (_currentRepeat + 1 < _repeatCount) {
      _currentRepeat++;
      await _loadAndPlay(s, a);
      return;
    }

    _currentRepeat = 0;
    final untilA = _continueUntilAyat;
    if (untilA == null || a >= untilA) {
      await stop();
      return;
    }
    await _loadAndPlay(s, a + 1);
  }

  void _onPosition(Duration p) {
    _position = p;
    notifyListeners();
  }

  void _onDuration(Duration? d) {
    _duration = d;
    notifyListeners();
  }

  @override
  void dispose() {
    _player.dispose();
    _http.close(force: true);
    super.dispose();
  }
}
