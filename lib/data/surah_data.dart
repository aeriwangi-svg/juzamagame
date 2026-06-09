/// Static Juz Amma data ported from the design prototype `data.js`.
/// All 37 surahs of Juz 30 with full ayat data (Arabic, latin, Indonesian, tajwid hints).
library;

import 'juz30/group_a.dart';
import 'juz30/group_b.dart';
import 'juz30/group_c.dart';
import 'juz30/group_d.dart';
import 'juz30/group_e.dart';
import 'juz30/group_f.dart';
import 'juz30/group_g.dart';
import 'juz30/group_h.dart';

class Surah {
  final int no;
  final String arabic;
  final String name;
  final String meaning;
  final int ayatCount;
  final bool locked;
  final int progress; // 0..100

  const Surah({
    required this.no,
    required this.arabic,
    required this.name,
    required this.meaning,
    required this.ayatCount,
    required this.locked,
    required this.progress,
  });
}

class AyatWord {
  final String ar;
  // m = madd, g = ghunnah, q = qalqalah, i = idgham, k = ikhfa
  final String? tajwid;
  const AyatWord(this.ar, [this.tajwid]);
}

class Ayat {
  final int no;
  final String arab;
  final List<AyatWord> words;
  final String latin;
  final String id;
  const Ayat({
    required this.no,
    required this.arab,
    required this.words,
    required this.latin,
    required this.id,
  });
}

class FullSurah {
  final int no;
  final String name;
  final String arabic;
  final String meaning;
  final List<Ayat> ayat;
  const FullSurah({
    required this.no,
    required this.name,
    required this.arabic,
    required this.meaning,
    required this.ayat,
  });
}

class Mission {
  final String id;
  final String title;
  final int xp;
  final String icon;
  final bool done;
  final int progress;
  final int target;
  const Mission({
    required this.id,
    required this.title,
    required this.xp,
    required this.icon,
    required this.done,
    required this.progress,
    required this.target,
  });
}

class Badge {
  final String id;
  final String name;
  final String icon;
  final int color;
  final bool earned;
  final String desc;
  const Badge({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.earned,
    required this.desc,
  });
}

const List<Surah> kJuz30 = [
  Surah(no: 78,  arabic: 'النَّبَأ',     name: 'An-Naba',       meaning: 'Berita Besar',      ayatCount: 40, locked: false, progress: 0),
  Surah(no: 79,  arabic: 'النَّازِعَات', name: "An-Nazi'at",    meaning: 'Malaikat-Malaikat', ayatCount: 46, locked: false, progress: 0),
  Surah(no: 80,  arabic: 'عَبَسَ',       name: 'Abasa',         meaning: 'Ia Bermuka Masam',  ayatCount: 42, locked: false, progress: 0),
  Surah(no: 81,  arabic: 'التَّكْوِير',   name: 'At-Takwir',     meaning: 'Menggulung',         ayatCount: 29, locked: false, progress: 0),
  Surah(no: 82,  arabic: 'الانْفِطَار',   name: 'Al-Infitar',    meaning: 'Terbelah',           ayatCount: 19, locked: false, progress: 0),
  Surah(no: 83,  arabic: 'المُطَفِّفِين',  name: 'Al-Mutaffifin', meaning: 'Orang Curang',       ayatCount: 36, locked: false, progress: 0),
  Surah(no: 84,  arabic: 'الانْشِقَاق',   name: 'Al-Insyiqaq',   meaning: 'Terbelah',           ayatCount: 25, locked: false, progress: 0),
  Surah(no: 85,  arabic: 'البُرُوج',     name: 'Al-Buruj',      meaning: 'Gugusan Bintang',    ayatCount: 22, locked: false, progress: 0),
  Surah(no: 86,  arabic: 'الطَّارِق',     name: 'At-Tariq',      meaning: 'Yang Datang Malam',  ayatCount: 17, locked: false, progress: 0),
  Surah(no: 87,  arabic: 'الأَعْلَى',     name: "Al-A'la",       meaning: 'Yang Paling Tinggi', ayatCount: 19, locked: false, progress: 0),
  Surah(no: 88,  arabic: 'الغَاشِيَة',   name: 'Al-Ghasyiyah',  meaning: 'Hari Pembalasan',    ayatCount: 26, locked: false, progress: 0),
  Surah(no: 89,  arabic: 'الفَجْر',       name: 'Al-Fajr',       meaning: 'Fajar',              ayatCount: 30, locked: false, progress: 0),
  Surah(no: 90,  arabic: 'البَلَد',       name: 'Al-Balad',      meaning: 'Negeri',             ayatCount: 20, locked: false, progress: 0),
  Surah(no: 91,  arabic: 'الشَّمْس',      name: 'Asy-Syams',     meaning: 'Matahari',           ayatCount: 15, locked: false, progress: 0),
  Surah(no: 92,  arabic: 'اللَّيْل',      name: 'Al-Lail',       meaning: 'Malam',              ayatCount: 21, locked: false, progress: 0),
  Surah(no: 93,  arabic: 'الضُّحَى',      name: 'Ad-Duha',       meaning: 'Waktu Dhuha',        ayatCount: 11, locked: false, progress: 0),
  Surah(no: 94,  arabic: 'الشَّرْح',      name: 'Asy-Syarh',     meaning: 'Melapangkan',        ayatCount: 8,  locked: false, progress: 0),
  Surah(no: 95,  arabic: 'التِّين',       name: 'At-Tin',        meaning: 'Buah Tin',           ayatCount: 8,  locked: false, progress: 0),
  Surah(no: 96,  arabic: 'العَلَق',       name: "Al-'Alaq",      meaning: 'Segumpal Darah',     ayatCount: 19, locked: false, progress: 0),
  Surah(no: 97,  arabic: 'القَدْر',       name: 'Al-Qadr',       meaning: 'Kemuliaan',          ayatCount: 5,  locked: false, progress: 0),
  Surah(no: 98,  arabic: 'البَيِّنَة',    name: 'Al-Bayyinah',   meaning: 'Bukti Nyata',        ayatCount: 8,  locked: false, progress: 0),
  Surah(no: 99,  arabic: 'الزَّلْزَلَة',   name: 'Az-Zalzalah',   meaning: 'Kegoncangan',        ayatCount: 8,  locked: false, progress: 0),
  Surah(no: 100, arabic: 'العَادِيَات',  name: "Al-'Adiyat",    meaning: 'Berlari Kencang',    ayatCount: 11, locked: false, progress: 0),
  Surah(no: 101, arabic: 'القَارِعَة',   name: "Al-Qari'ah",    meaning: 'Hari Kiamat',        ayatCount: 11, locked: false, progress: 0),
  Surah(no: 102, arabic: 'التَّكَاثُر',   name: 'At-Takasur',    meaning: 'Bermegah-megahan',   ayatCount: 8,  locked: false, progress: 0),
  Surah(no: 103, arabic: 'العَصْر',       name: "Al-'Asr",       meaning: 'Masa',               ayatCount: 3,  locked: false, progress: 0),
  Surah(no: 104, arabic: 'الهُمَزَة',    name: 'Al-Humazah',    meaning: 'Pengumpat',          ayatCount: 9,  locked: false, progress: 0),
  Surah(no: 105, arabic: 'الفِيل',         name: 'Al-Fil',        meaning: 'Gajah',              ayatCount: 5,  locked: false, progress: 0),
  Surah(no: 106, arabic: 'قُرَيْش',       name: 'Quraisy',       meaning: 'Suku Quraisy',       ayatCount: 4,  locked: false, progress: 0),
  Surah(no: 107, arabic: 'المَاعُون',    name: "Al-Ma'un",      meaning: 'Barang Berguna',     ayatCount: 7,  locked: false, progress: 0),
  Surah(no: 108, arabic: 'الكَوْثَر',     name: 'Al-Kausar',     meaning: 'Nikmat Banyak',      ayatCount: 3,  locked: false, progress: 0),
  Surah(no: 109, arabic: 'الكَافِرُون',   name: 'Al-Kafirun',    meaning: 'Orang Kafir',        ayatCount: 6,  locked: false, progress: 0),
  Surah(no: 110, arabic: 'النَّصْر',       name: 'An-Nasr',       meaning: 'Pertolongan',        ayatCount: 3,  locked: false, progress: 0),
  Surah(no: 111, arabic: 'المَسَد',       name: 'Al-Masad',      meaning: 'Tali Sabut',         ayatCount: 5,  locked: false, progress: 0),
  Surah(no: 112, arabic: 'الإِخْلَاص',    name: 'Al-Ikhlas',     meaning: 'Ikhlas',             ayatCount: 4,  locked: false, progress: 0),
  Surah(no: 113, arabic: 'الفَلَق',       name: 'Al-Falaq',      meaning: 'Waktu Subuh',        ayatCount: 5,  locked: false, progress: 0),
  Surah(no: 114, arabic: 'النَّاس',       name: 'An-Nas',        meaning: 'Manusia',            ayatCount: 6,  locked: false, progress: 0),
];

/// Lookup of fully-detailed surah data, keyed by surah number.
/// Covers all 37 surahs of Juz 30.
FullSurah? fullSurahByNo(int no) => _kFullSurahByNo[no];

const Map<int, FullSurah> _kFullSurahByNo = {
  78: kSurah78,
  79: kSurah79,
  80: kSurah80,
  81: kSurah81,
  82: kSurah82,
  83: kSurah83,
  84: kSurah84,
  85: kSurah85,
  86: kSurah86,
  87: kSurah87,
  88: kSurah88,
  89: kSurah89,
  90: kSurah90,
  91: kSurah91,
  92: kSurah92,
  93: kSurah93,
  94: kSurah94,
  95: kSurah95,
  96: kSurah96,
  97: kSurah97,
  98: kSurah98,
  99: kSurah99,
  100: kSurah100,
  101: kSurah101,
  102: kSurah102,
  103: kSurah103,
  104: kSurah104,
  105: kSurah105,
  106: kSurah106,
  107: kSurah107,
  108: kSurah108,
  109: kSurah109,
  110: kSurah110,
  111: kSurah111,
  112: kSurah112,
  113: kAlFalaq,
  114: kSurah114,
};

/// Madaniyah surahs in Juz 30 according to most scholarly classifications.
/// Used by the reader header to label each surah accurately.
const Set<int> _kMadaniyahInJuz30 = {98, 99, 110};

/// Returns "MAKKIYAH" or "MADANIYAH" for a Juz-30 surah number.
String surahOrigin(int no) =>
    _kMadaniyahInJuz30.contains(no) ? 'MADANIYAH' : 'MAKKIYAH';

const FullSurah kAlFalaq = FullSurah(
  no: 113,
  name: 'Al-Falaq',
  arabic: 'الفَلَق',
  meaning: 'Waktu Subuh',
  ayat: [
    Ayat(
      no: 1,
      arab: 'قُلْ أَعُوذُ بِرَبِّ ٱلْفَلَقِ',
      words: [
        AyatWord('قُلْ', 'q'),
        AyatWord('أَعُوذُ', 'm'),
        AyatWord('بِرَبِّ'),
        AyatWord('ٱلْفَلَقِ'),
      ],
      latin: "Qul a'ūżu birabbil-falaq",
      id: 'Katakanlah, "Aku berlindung kepada Tuhan yang menguasai subuh (fajar),',
    ),
    Ayat(
      no: 2,
      arab: 'مِن شَرِّ مَا خَلَقَ',
      words: [
        AyatWord('مِن'),
        AyatWord('شَرِّ'),
        AyatWord('مَا', 'm'),
        AyatWord('خَلَقَ', 'q'),
      ],
      latin: 'Min syarri mā khalaq',
      id: 'dari kejahatan (makhluk yang) Dia ciptakan,',
    ),
    Ayat(
      no: 3,
      arab: 'وَمِن شَرِّ غَاسِقٍ إِذَا وَقَبَ',
      words: [
        AyatWord('وَمِن'),
        AyatWord('شَرِّ'),
        AyatWord('غَاسِقٍ', 'm'),
        AyatWord('إِذَا', 'm'),
        AyatWord('وَقَبَ', 'q'),
      ],
      latin: 'Wa min syarri gāsiqin iżā waqab',
      id: 'dan dari kejahatan malam apabila telah gelap gulita,',
    ),
    Ayat(
      no: 4,
      arab: 'وَمِن شَرِّ ٱلنَّفَّاثَاتِ فِي ٱلْعُقَدِ',
      words: [
        AyatWord('وَمِن'),
        AyatWord('شَرِّ'),
        AyatWord('ٱلنَّفَّاثَاتِ', 'g'),
        AyatWord('فِي'),
        AyatWord('ٱلْعُقَدِ'),
      ],
      latin: "Wa min syarrin-naffāṡāti fil-'uqad",
      id: 'dan dari kejahatan (perempuan-perempuan) penyihir yang meniup pada buhul-buhul (talinya),',
    ),
    Ayat(
      no: 5,
      arab: 'وَمِن شَرِّ حَاسِدٍ إِذَا حَسَدَ',
      words: [
        AyatWord('وَمِن'),
        AyatWord('شَرِّ'),
        AyatWord('حَاسِدٍ', 'm'),
        AyatWord('إِذَا', 'm'),
        AyatWord('حَسَدَ'),
      ],
      latin: 'Wa min syarri ḥāsidin iżā ḥasad',
      id: 'dan dari kejahatan orang yang dengki apabila ia dengki."',
    ),
  ],
);

const List<Mission> kMissions = [
  Mission(id: 'm1', title: 'Hafal 1 ayat baru',      xp: 20, icon: '✨', done: false, progress: 0, target: 1),
  Mission(id: 'm2', title: 'Dengar murottal 5 menit', xp: 15, icon: '🎧', done: false, progress: 0, target: 5),
  Mission(id: 'm3', title: 'Main 1 mini game',        xp: 10, icon: '🎮', done: false, progress: 0, target: 1),
  Mission(id: 'm4', title: 'Ulangi surat kemarin',    xp: 15, icon: '🔁', done: false, progress: 0, target: 1),
];

const List<Badge> kBadges = [
  Badge(id: 'b1', name: 'Sahabat Quran',  icon: '📖', color: 0xFFFF8B3D, earned: false, desc: 'Buka 5 surat'),
  Badge(id: 'b2', name: 'Bintang Subuh',  icon: '🌟', color: 0xFFFFC93C, earned: false, desc: 'Belajar pagi 3x'),
  Badge(id: 'b3', name: 'Hafal 10 Ayat',  icon: '🏅', color: 0xFF7B5EA7, earned: false, desc: 'Hafal 10 ayat'),
  Badge(id: 'b4', name: 'Streak 7 Hari',  icon: '🔥', color: 0xFFFF6B6B, earned: false, desc: 'Belajar 7 hari berturut'),
  Badge(id: 'b5', name: 'Tajwid Pro',     icon: '🎯', color: 0xFF2EC4B6, earned: false, desc: 'Lulus quiz tajwid'),
  Badge(id: 'b6', name: 'Hafal 1 Surat',  icon: '👑', color: 0xFFFF6F91, earned: false, desc: 'Hafal 1 surat penuh'),
  Badge(id: 'b7', name: 'Master Hijaiyah',icon: '🧩', color: 0xFF5BC8F7, earned: false, desc: 'Lulus memory hijaiyah'),
  Badge(id: 'b8', name: 'Anak Sholeh',    icon: '👏', color: 0xFF6BC95C, earned: false, desc: '30 hari aktif'),
];
