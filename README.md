# Hafalan Juz Amma — Aplikasi Anak

Flutter Android app yang mengimplementasikan prototype Claude Design "Hafalan
Juz Amma" untuk anak usia 4–12 tahun. Mengikuti vibe Duolingo Kids dengan
mascot islami, palet hangat orange/pink/purple, tipografi Fredoka + Nunito,
dan tulisan Arab Scheherazade New.

## Fitur yang sudah jalan

- **Splash + Onboarding** (3 slide) dengan pemilih mascot
- **Beranda** — XP/level/streak/koin, kartu lanjut hafalan Al-Falaq, tile
  cepat ke daftar surat / mode hafalan / mini game / hadiah, dan daftar misi
  hari ini
- **Daftar Surat** — 37 surat Juz Amma dengan filter (Semua / Sedang Hafal /
  Selesai), progress bar per surat, lock state untuk surat panjang
- **Reader Al-Falaq** — Arab + Latin + arti, toggle tampilan, tajwid berwarna
  (Ghunnah / Madd / Qalqalah / Idgham / Ikhfa), simulasi audio dengan
  word-highlight berjalan, kontrol kecepatan
- **Mode Hafalan** — fokus 1 ayat, tap untuk sembunyikan, loop counter,
  background bintang malam, mascot pemberi semangat
- **Reward** — confetti + starburst + reward XP/koin/streak
- **Mini Games** — Susun Ayat, Tebak Surat, Memory Hijaiyah (fully playable;
  Puzzle Masjid & Sambung Ayat ditandai "Segera")
- **Parent Dashboard** — chart aktivitas mingguan, target harian, pengaturan
- **Profil** — koleksi mascot (Yusuf, Aisyah, Burpi, Mimi) dan lencana
- **Streak & Misi Harian** — kalender 7 hari, hadiah mingguan

State persisten via `shared_preferences` (mascot pilihan, nama anak, level,
XP, koin, streak).

## Menjalankan

```bash
flutter pub get
flutter run               # debug
flutter run --release     # release pada device fisik
```

Aplikasi butuh internet saat pertama dijalankan karena Google Fonts akan
mengunduh Fredoka, Nunito, dan Scheherazade New, lalu cache untuk pemakaian
offline berikutnya.

## Build untuk produksi

```bash
flutter build apk --release          # APK
flutter build appbundle --release    # AAB untuk Play Store
```

Output:
- `build/app/outputs/flutter-apk/app-release.apk`
- `build/app/outputs/bundle/release/app-release.aab`

R8 + resource shrinking sudah dinyalakan di `android/app/build.gradle.kts`.

### Signing untuk Play Store

1. Buat keystore upload:
   ```bash
   keytool -genkey -v -keystore $HOME/juz-amma-upload.jks \
     -keyalg RSA -keysize 2048 -validity 10000 -alias juz-amma
   ```
2. Salin `android/key.properties.template` ke `android/key.properties` dan
   isi `storePassword`, `keyPassword`, `keyAlias`, `storeFile` (path absolut
   ke `.jks`).
3. `flutter build appbundle --release` akan otomatis pakai keystore tersebut.
4. **Jangan** commit `key.properties` atau file `.jks` ke git.

## Struktur kode

```
lib/
  main.dart                  # entry + splash/onboarding gating
  theme.dart                 # design tokens (warna, font, shadow chunky)
  data/surah_data.dart       # data Juz Amma + ayat Al-Falaq + misi + lencana
  state/app_state.dart       # ChangeNotifier + shared_preferences
  widgets/
    mascot.dart              # CustomPainter untuk Yusuf/Aisyah/Burpi/Mimi
    ui_primitives.dart       # ChunkyBtn, Pill, ProgressBar, Confetti, FloatBg
    bottom_nav.dart          # bottom navigation custom
  screens/
    splash_screen.dart
    onboarding_screen.dart
    app_shell.dart           # shell dengan bottom nav (Home/Surat/Game/Profil/Ortu)
    home_screen.dart
    surah_list_screen.dart
    reader_screen.dart
    hafalan_screen.dart
    reward_screen.dart
    profile_screen.dart
    streak_screen.dart
    parent_screen.dart
    games/
      games_hub_screen.dart
      susun_ayat_screen.dart
      tebak_surat_screen.dart
      memory_hijaiyah_screen.dart
```

## Yang belum & perlu diselesaikan untuk full produksi

Prototype Claude Design hanya berisi mockup visual. Item berikut perlu
ditambahkan secara terpisah karena butuh aset/akun eksternal:

- **Audio murottal asli** (MP3/OGG) + pemain audio (mis. `just_audio`). Saat
  ini playback masih simulasi — word-highlight berjalan berdasarkan timer.
- **Konten ayat lengkap** untuk 36 surat selain Al-Falaq. Tinggal ditambahkan
  ke `lib/data/surah_data.dart` mengikuti pola `kAlFalaq`.
- **Icon launcher kustom**. Saat ini masih ikon default Flutter; gunakan
  `flutter_launcher_icons` dengan logo Hafalan Juz Amma.
- **Firebase Analytics / Crashlytics** (opsional, kalau ingin tracking).
- **AdMob non-intrusive** (kalau monetisasi diaktifkan; ada policy ketat
  untuk apps yang menarget anak — Family Policy + COPPA).
- **In-app purchase / subscription** untuk unlock theme & mascot premium.
- **Tema malam / pastel / ramadhan** — token sudah disiapkan di
  `theme.dart` (`AppColors`), tinggal di-wire ke `ThemeMode` switcher.
- **Voice recording** anak rekam hafalan & playback (`record` + `just_audio`).

Semua item di atas terstruktur dengan baik untuk ditambahkan tanpa mengubah
arsitektur saat ini.
