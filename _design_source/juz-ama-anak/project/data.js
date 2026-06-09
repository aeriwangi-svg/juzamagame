// Juz Amma data — sample subset for the prototype.
// All 37 surahs of Juz 30 listed; Al-Falaq (113) has full ayat data.

window.D = {};

D.juz30 = [
  { no: 78,  arabic: 'النَّبَأ',     name: 'An-Naba',      meaning: 'Berita Besar',     ayat: 40, locked: true,  progress: 0 },
  { no: 79,  arabic: 'النَّازِعَات', name: 'An-Nazi\u2018at', meaning: 'Malaikat-Malaikat', ayat: 46, locked: true, progress: 0 },
  { no: 80,  arabic: 'عَبَسَ',       name: 'Abasa',        meaning: 'Ia Bermuka Masam', ayat: 42, locked: true,  progress: 0 },
  { no: 81,  arabic: 'التَّكْوِير',   name: 'At-Takwir',    meaning: 'Menggulung',       ayat: 29, locked: true,  progress: 0 },
  { no: 82,  arabic: 'الانْفِطَار',   name: 'Al-Infitar',   meaning: 'Terbelah',         ayat: 19, locked: true,  progress: 0 },
  { no: 83,  arabic: 'المُطَفِّفِين',  name: 'Al-Mutaffifin',meaning: 'Orang Curang',     ayat: 36, locked: true,  progress: 0 },
  { no: 84,  arabic: 'الانْشِقَاق',   name: 'Al-Insyiqaq',  meaning: 'Terbelah',         ayat: 25, locked: true,  progress: 0 },
  { no: 85,  arabic: 'البُرُوج',     name: 'Al-Buruj',     meaning: 'Gugusan Bintang',  ayat: 22, locked: true,  progress: 0 },
  { no: 86,  arabic: 'الطَّارِق',     name: 'At-Tariq',     meaning: 'Yang Datang Malam',ayat: 17, locked: true,  progress: 0 },
  { no: 87,  arabic: 'الأَعْلَى',     name: 'Al-A\u2018la', meaning: 'Yang Paling Tinggi',ayat: 19,locked: true, progress: 0 },
  { no: 88,  arabic: 'الغَاشِيَة',   name: 'Al-Ghasyiyah', meaning: 'Hari Pembalasan',  ayat: 26, locked: true,  progress: 0 },
  { no: 89,  arabic: 'الفَجْر',       name: 'Al-Fajr',      meaning: 'Fajar',            ayat: 30, locked: true,  progress: 0 },
  { no: 90,  arabic: 'البَلَد',       name: 'Al-Balad',     meaning: 'Negeri',           ayat: 20, locked: true,  progress: 0 },
  { no: 91,  arabic: 'الشَّمْس',      name: 'Asy-Syams',    meaning: 'Matahari',         ayat: 15, locked: true,  progress: 0 },
  { no: 92,  arabic: 'اللَّيْل',      name: 'Al-Lail',      meaning: 'Malam',            ayat: 21, locked: true,  progress: 0 },
  { no: 93,  arabic: 'الضُّحَى',      name: 'Ad-Duha',      meaning: 'Waktu Dhuha',      ayat: 11, locked: false, progress: 0 },
  { no: 94,  arabic: 'الشَّرْح',      name: 'Asy-Syarh',    meaning: 'Melapangkan',      ayat: 8,  locked: false, progress: 0 },
  { no: 95,  arabic: 'التِّين',       name: 'At-Tin',       meaning: 'Buah Tin',         ayat: 8,  locked: false, progress: 25 },
  { no: 96,  arabic: 'العَلَق',       name: 'Al-\u2018Alaq',meaning: 'Segumpal Darah',   ayat: 19, locked: false, progress: 0 },
  { no: 97,  arabic: 'القَدْر',       name: 'Al-Qadr',      meaning: 'Kemuliaan',        ayat: 5,  locked: false, progress: 60 },
  { no: 98,  arabic: 'البَيِّنَة',    name: 'Al-Bayyinah',  meaning: 'Bukti Nyata',      ayat: 8,  locked: false, progress: 0 },
  { no: 99,  arabic: 'الزَّلْزَلَة',   name: 'Az-Zalzalah',  meaning: 'Kegoncangan',      ayat: 8,  locked: false, progress: 0 },
  { no: 100, arabic: 'العَادِيَات',  name: 'Al-\u2018Adiyat',meaning: 'Berlari Kencang',ayat: 11, locked: false, progress: 0 },
  { no: 101, arabic: 'القَارِعَة',   name: 'Al-Qari\u2018ah',meaning: 'Hari Kiamat',    ayat: 11, locked: false, progress: 0 },
  { no: 102, arabic: 'التَّكَاثُر',   name: 'At-Takasur',   meaning: 'Bermegah-megahan', ayat: 8,  locked: false, progress: 0 },
  { no: 103, arabic: 'العَصْر',       name: 'Al-\u2018Asr', meaning: 'Masa',             ayat: 3,  locked: false, progress: 100 },
  { no: 104, arabic: 'الهُمَزَة',    name: 'Al-Humazah',   meaning: 'Pengumpat',        ayat: 9,  locked: false, progress: 0 },
  { no: 105, arabic: 'الفِيل',         name: 'Al-Fil',       meaning: 'Gajah',            ayat: 5,  locked: false, progress: 100 },
  { no: 106, arabic: 'قُرَيْش',       name: 'Quraisy',      meaning: 'Suku Quraisy',     ayat: 4,  locked: false, progress: 75 },
  { no: 107, arabic: 'المَاعُون',    name: 'Al-Ma\u2018un',meaning: 'Barang Berguna',   ayat: 7,  locked: false, progress: 50 },
  { no: 108, arabic: 'الكَوْثَر',     name: 'Al-Kausar',    meaning: 'Nikmat Banyak',    ayat: 3,  locked: false, progress: 100 },
  { no: 109, arabic: 'الكَافِرُون',   name: 'Al-Kafirun',   meaning: 'Orang Kafir',      ayat: 6,  locked: false, progress: 100 },
  { no: 110, arabic: 'النَّصْر',       name: 'An-Nasr',      meaning: 'Pertolongan',      ayat: 3,  locked: false, progress: 100 },
  { no: 111, arabic: 'المَسَد',       name: 'Al-Masad',     meaning: 'Tali Sabut',       ayat: 5,  locked: false, progress: 80 },
  { no: 112, arabic: 'الإِخْلَاص',    name: 'Al-Ikhlas',    meaning: 'Ikhlas',           ayat: 4,  locked: false, progress: 100 },
  { no: 113, arabic: 'الفَلَق',       name: 'Al-Falaq',     meaning: 'Waktu Subuh',      ayat: 5,  locked: false, progress: 40 },
  { no: 114, arabic: 'النَّاس',       name: 'An-Nas',       meaning: 'Manusia',          ayat: 6,  locked: false, progress: 100 },
];

// Full ayat data for the demo surah (Al-Falaq, 113)
// Each word carries a `t` (tajwid) hint for color highlighting — simplified.
//   m=madd  g=ghunnah  q=qalqalah  i=idgham  k=ikhfa
D.alFalaq = {
  no: 113,
  name: 'Al-Falaq',
  arabic: 'الفَلَق',
  meaning: 'Waktu Subuh',
  ayatCount: 5,
  ayat: [
    {
      no: 1,
      arab: 'قُلْ أَعُوذُ بِرَبِّ ٱلْفَلَقِ',
      words: [
        { ar: 'قُلْ', t: 'q' },
        { ar: 'أَعُوذُ', t: 'm' },
        { ar: 'بِرَبِّ' },
        { ar: 'ٱلْفَلَقِ' },
      ],
      latin: 'Qul a\u2018\u016B\u017Cu birabbil-falaq',
      id: 'Katakanlah, "Aku berlindung kepada Tuhan yang menguasai subuh (fajar),',
    },
    {
      no: 2,
      arab: 'مِن شَرِّ مَا خَلَقَ',
      words: [
        { ar: 'مِن' },
        { ar: 'شَرِّ' },
        { ar: 'مَا', t: 'm' },
        { ar: 'خَلَقَ', t: 'q' },
      ],
      latin: 'Min syarri m\u0101 khalaq',
      id: 'dari kejahatan (makhluk yang) Dia ciptakan,',
    },
    {
      no: 3,
      arab: 'وَمِن شَرِّ غَاسِقٍ إِذَا وَقَبَ',
      words: [
        { ar: 'وَمِن' },
        { ar: 'شَرِّ' },
        { ar: 'غَاسِقٍ', t: 'm' },
        { ar: 'إِذَا', t: 'm' },
        { ar: 'وَقَبَ', t: 'q' },
      ],
      latin: 'Wa min syarri g\u0101siqin i\u017C\u0101 waqab',
      id: 'dan dari kejahatan malam apabila telah gelap gulita,',
    },
    {
      no: 4,
      arab: 'وَمِن شَرِّ ٱلنَّفَّاثَاتِ فِي ٱلْعُقَدِ',
      words: [
        { ar: 'وَمِن' },
        { ar: 'شَرِّ' },
        { ar: 'ٱلنَّفَّاثَاتِ', t: 'g' },
        { ar: 'فِي' },
        { ar: 'ٱلْعُقَدِ' },
      ],
      latin: 'Wa min syarrin-naff\u0101\u1E61\u0101ti fil-\u2018uqad',
      id: 'dan dari kejahatan (perempuan-perempuan) penyihir yang meniup pada buhul-buhul (talinya),',
    },
    {
      no: 5,
      arab: 'وَمِن شَرِّ حَاسِدٍ إِذَا حَسَدَ',
      words: [
        { ar: 'وَمِن' },
        { ar: 'شَرِّ' },
        { ar: 'حَاسِدٍ', t: 'm' },
        { ar: 'إِذَا', t: 'm' },
        { ar: 'حَسَدَ' },
      ],
      latin: 'Wa min syarri \u1E25\u0101sidin i\u017C\u0101 \u1E25asad',
      id: 'dan dari kejahatan orang yang dengki apabila ia dengki."',
    },
  ],
};

// Daily missions
D.missions = [
  { id: 'm1', title: 'Hafal 1 ayat baru',     xp: 20, icon: '\u2728', done: true,  progress: 1, target: 1 },
  { id: 'm2', title: 'Dengar murottal 5 menit',xp: 15, icon: '\uD83C\uDFA7', done: false, progress: 3, target: 5 },
  { id: 'm3', title: 'Main 1 mini game',       xp: 10, icon: '\uD83C\uDFAE', done: false, progress: 0, target: 1 },
  { id: 'm4', title: 'Ulangi surat kemarin',   xp: 15, icon: '\uD83D\uDD01', done: false, progress: 0, target: 1 },
];

// Badge collection
D.badges = [
  { id: 'b1', name: 'Sahabat Quran', icon: '\uD83D\uDCD6', color: '#FF8B3D', earned: true,  desc: 'Buka 5 surat' },
  { id: 'b2', name: 'Bintang Subuh', icon: '\uD83C\uDF1F', color: '#FFC93C', earned: true,  desc: 'Belajar pagi 3x' },
  { id: 'b3', name: 'Hafal 10 Ayat', icon: '\uD83C\uDFC5', color: '#7B5EA7', earned: true,  desc: 'Hafal 10 ayat' },
  { id: 'b4', name: 'Streak 7 Hari', icon: '\uD83D\uDD25', color: '#FF6B6B', earned: false, desc: 'Belajar 7 hari berturut' },
  { id: 'b5', name: 'Tajwid Pro',    icon: '\uD83C\uDFAF', color: '#2EC4B6', earned: false, desc: 'Lulus quiz tajwid' },
  { id: 'b6', name: 'Hafal 1 Surat', icon: '\uD83D\uDC51', color: '#FF6F91', earned: true,  desc: 'Hafal 1 surat penuh' },
  { id: 'b7', name: 'Master Hijaiyah',icon: '\uD83E\uDDE9', color: '#5BC8F7', earned: false, desc: 'Lulus memory hijaiyah' },
  { id: 'b8', name: 'Anak Sholeh',   icon: '\uD83D\uDC4F', color: '#6BC95C', earned: false, desc: '30 hari aktif' },
];
