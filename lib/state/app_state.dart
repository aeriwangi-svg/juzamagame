import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum MascotKind { yusuf, aisyah, burpi, mimi }

String mascotLabel(MascotKind m) {
  switch (m) {
    case MascotKind.yusuf:
      return 'Yusuf';
    case MascotKind.aisyah:
      return 'Aisyah';
    case MascotKind.burpi:
      return 'Burpi';
    case MascotKind.mimi:
      return 'Mimi';
  }
}

class AppState extends ChangeNotifier {
  static const _kMascot = 'mascot';
  static const _kKidName = 'kid_name';
  static const _kKidAge = 'kid_age';
  static const _kStreak = 'streak';
  static const _kCoins = 'coins';
  static const _kXp = 'xp';
  static const _kLevel = 'level';
  static const _kOnboarded = 'onboarded';
  static const _kLastSurah = 'last_surah';
  static const _kLastAyat = 'last_ayat';
  static const _kParentPin = 'parent_pin';
  static const _kReminders = 'pref_reminders';
  static const _kScreenLimit = 'pref_screen_limit';
  static const _kDoNotDisturb = 'pref_dnd';
  static const _kRealRewards = 'pref_real_rewards';
  static const _kCompletedSurahs = 'completed_surahs';
  static const _kOpenedSurahs = 'opened_surahs';
  static const _kGamesPlayed = 'games_played';

  MascotKind _mascot = MascotKind.yusuf;
  String _name = 'Hafidz';
  int _age = 6;
  int _streak = 0;
  int _coins = 0;
  int _xp = 0;
  int _level = 1;
  bool _onboarded = false;
  bool _loaded = false;
  int _lastSurahNo = 113;
  int _lastAyatIdx = 0;
  // PIN starts empty so parent must set it on first visit to the parent area.
  String _parentPin = '';
  bool _prefReminders = true;
  bool _prefScreenLimit = false;
  bool _prefDoNotDisturb = true;
  bool _prefRealRewards = false;
  Set<int> _completedSurahs = {};
  Set<int> _openedSurahs = {};
  int _gamesPlayed = 0;

  MascotKind get mascot => _mascot;
  String get name => _name;
  int get age => _age;
  int get streak => _streak;
  int get coins => _coins;
  int get xp => _xp;
  int get level => _level;
  int get xpNext => 500;
  bool get onboarded => _onboarded;
  bool get loaded => _loaded;
  int get lastSurahNo => _lastSurahNo;
  int get lastAyatIdx => _lastAyatIdx;
  String get parentPin => _parentPin;
  bool get hasParentPin => _parentPin.isNotEmpty;
  bool get prefReminders => _prefReminders;
  bool get prefScreenLimit => _prefScreenLimit;
  bool get prefDoNotDisturb => _prefDoNotDisturb;
  bool get prefRealRewards => _prefRealRewards;
  Set<int> get completedSurahs => _completedSurahs;
  Set<int> get openedSurahs => _openedSurahs;
  int get gamesPlayed => _gamesPlayed;
  int get completedCount => _completedSurahs.length;

  /// 0 for not started, 100 for completed. Future versions may add partials.
  int progressOf(int surahNo) => _completedSurahs.contains(surahNo) ? 100 : 0;
  bool isSurahCompleted(int surahNo) => _completedSurahs.contains(surahNo);

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    final m = p.getString(_kMascot);
    if (m != null) {
      _mascot = MascotKind.values.firstWhere(
        (e) => e.name == m,
        orElse: () => MascotKind.yusuf,
      );
    }
    _name = p.getString(_kKidName) ?? _name;
    _age = p.getInt(_kKidAge) ?? _age;
    _streak = p.getInt(_kStreak) ?? _streak;
    _coins = p.getInt(_kCoins) ?? _coins;
    _xp = p.getInt(_kXp) ?? _xp;
    _level = p.getInt(_kLevel) ?? _level;
    _onboarded = p.getBool(_kOnboarded) ?? false;
    _lastSurahNo = p.getInt(_kLastSurah) ?? _lastSurahNo;
    _lastAyatIdx = p.getInt(_kLastAyat) ?? _lastAyatIdx;
    _parentPin = p.getString(_kParentPin) ?? _parentPin;
    _prefReminders = p.getBool(_kReminders) ?? _prefReminders;
    _prefScreenLimit = p.getBool(_kScreenLimit) ?? _prefScreenLimit;
    _prefDoNotDisturb = p.getBool(_kDoNotDisturb) ?? _prefDoNotDisturb;
    _prefRealRewards = p.getBool(_kRealRewards) ?? _prefRealRewards;
    _completedSurahs = _readIntSet(p, _kCompletedSurahs);
    _openedSurahs = _readIntSet(p, _kOpenedSurahs);
    _gamesPlayed = p.getInt(_kGamesPlayed) ?? 0;
    _loaded = true;
    notifyListeners();
  }

  Set<int> _readIntSet(SharedPreferences p, String key) {
    final raw = p.getStringList(key);
    if (raw == null) return {};
    final out = <int>{};
    for (final s in raw) {
      final n = int.tryParse(s);
      if (n != null) out.add(n);
    }
    return out;
  }

  Future<void> _writeIntSet(SharedPreferences p, String key, Set<int> set) async {
    await p.setStringList(key, set.map((e) => e.toString()).toList());
  }

  /// Mark a surah completed (called when user finishes hafalan flow). Idempotent.
  Future<void> markSurahCompleted(int surahNo) async {
    if (_completedSurahs.contains(surahNo)) return;
    _completedSurahs.add(surahNo);
    notifyListeners();
    final p = await SharedPreferences.getInstance();
    await _writeIntSet(p, _kCompletedSurahs, _completedSurahs);
  }

  /// Mark a surah opened in the reader (for the "Sahabat Quran" badge).
  Future<void> markSurahOpened(int surahNo) async {
    if (_openedSurahs.contains(surahNo)) return;
    _openedSurahs.add(surahNo);
    notifyListeners();
    final p = await SharedPreferences.getInstance();
    await _writeIntSet(p, _kOpenedSurahs, _openedSurahs);
  }

  Future<void> incrementGamesPlayed() async {
    _gamesPlayed++;
    notifyListeners();
    final p = await SharedPreferences.getInstance();
    await p.setInt(_kGamesPlayed, _gamesPlayed);
  }

  /// Wipes all child-facing state. Used by the parent "reset data" action.
  Future<void> resetAllProgress() async {
    _streak = 0;
    _coins = 0;
    _xp = 0;
    _level = 1;
    _lastSurahNo = 113;
    _lastAyatIdx = 0;
    _completedSurahs = {};
    _openedSurahs = {};
    _gamesPlayed = 0;
    notifyListeners();
    final p = await SharedPreferences.getInstance();
    await p.remove(_kStreak);
    await p.remove(_kCoins);
    await p.remove(_kXp);
    await p.remove(_kLevel);
    await p.remove(_kLastSurah);
    await p.remove(_kLastAyat);
    await p.remove(_kCompletedSurahs);
    await p.remove(_kOpenedSurahs);
    await p.remove(_kGamesPlayed);
  }

  Future<void> setLastPosition(int surahNo, int ayatIdx) async {
    _lastSurahNo = surahNo;
    _lastAyatIdx = ayatIdx;
    notifyListeners();
    final p = await SharedPreferences.getInstance();
    await p.setInt(_kLastSurah, surahNo);
    await p.setInt(_kLastAyat, ayatIdx);
  }

  Future<void> setParentPin(String pin) async {
    _parentPin = pin;
    notifyListeners();
    final p = await SharedPreferences.getInstance();
    await p.setString(_kParentPin, pin);
  }

  Future<void> setPref({
    bool? reminders,
    bool? screenLimit,
    bool? doNotDisturb,
    bool? realRewards,
  }) async {
    if (reminders != null) _prefReminders = reminders;
    if (screenLimit != null) _prefScreenLimit = screenLimit;
    if (doNotDisturb != null) _prefDoNotDisturb = doNotDisturb;
    if (realRewards != null) _prefRealRewards = realRewards;
    notifyListeners();
    final p = await SharedPreferences.getInstance();
    if (reminders != null) await p.setBool(_kReminders, reminders);
    if (screenLimit != null) await p.setBool(_kScreenLimit, screenLimit);
    if (doNotDisturb != null) await p.setBool(_kDoNotDisturb, doNotDisturb);
    if (realRewards != null) await p.setBool(_kRealRewards, realRewards);
  }

  Future<void> setMascot(MascotKind m) async {
    _mascot = m;
    notifyListeners();
    final p = await SharedPreferences.getInstance();
    await p.setString(_kMascot, m.name);
  }

  Future<void> completeOnboarding({String? name, int? age}) async {
    if (name != null && name.isNotEmpty) _name = name;
    if (age != null) _age = age;
    _onboarded = true;
    notifyListeners();
    final p = await SharedPreferences.getInstance();
    await p.setBool(_kOnboarded, true);
    await p.setString(_kKidName, _name);
    await p.setInt(_kKidAge, _age);
  }

  Future<void> updateProfile({String? name, int? age}) async {
    var changed = false;
    if (name != null && name.trim().isNotEmpty && name.trim() != _name) {
      _name = name.trim();
      changed = true;
    }
    if (age != null && age != _age && age >= 3 && age <= 17) {
      _age = age;
      changed = true;
    }
    if (!changed) return;
    notifyListeners();
    final p = await SharedPreferences.getInstance();
    await p.setString(_kKidName, _name);
    await p.setInt(_kKidAge, _age);
  }

  Future<void> grantReward({int xpDelta = 0, int coinsDelta = 0, int streakDelta = 0}) async {
    _xp += xpDelta;
    _coins += coinsDelta;
    _streak += streakDelta;
    while (_xp >= xpNext) {
      _xp -= xpNext;
      _level += 1;
    }
    notifyListeners();
    final p = await SharedPreferences.getInstance();
    await p.setInt(_kXp, _xp);
    await p.setInt(_kCoins, _coins);
    await p.setInt(_kStreak, _streak);
    await p.setInt(_kLevel, _level);
  }
}
