# Kuis Software Engineer

## Ringkasan

`Kuis Software Engineer` adalah aplikasi Flutter sederhana untuk latihan kuis teknis. Aplikasi ini menyediakan:

- Halaman berisi daftar kategori kuis (Linux, DevOps, Networking, Programming, Cloud, Docker, dan Kubernetes).
- Halaman catatan kehadiran (user dapat menulis catatan harian dan menyimpannya secara lokal).
- Halaman kuis yang mengambil pertanyaan dari API eksternal (dikonfigurasi via file .env) dengan 10 pertanyaan per kuis.
- Halaman riwayat kuis yang menyimpan hasil (skor, benar/salah, persentase, grade).

## Fitur utama

- Tampilan utama dibuat dengan Sliver UI dan card yang ditata vertikal.
- Pengambilan soal menggunakan API dengan caching sederhana dan penanganan error.
- Penyimpanan lokal untuk catatan dan riwayat kuis menggunakan `shared_preferences` dengan mekanisme pembersihan otomatis untuk menjaga ukuran storage.
- Navigasi modern dan antarmuka yang disesuaikan untuk pengalaman yang rapi dan minimalis.

## Struktur proyek (ringkasan)

- `lib/main.dart` — entry point dan konfigurasi navigation.
- `lib/screens/` — layar-layar UI utama:
  - `home_screen.dart`, `quiz_screen.dart`, `attendance_screen.dart`, `result_screen.dart`, `quiz_history_screen.dart`.
- `lib/controllers/` — controller GetX untuk state management.
- `lib/services/` — layanan untuk API dan penyimpanan lokal (`api_service.dart`, `storage_service.dart`, `quiz_history_service.dart`).
- `lib/models/` — model data (`question_model.dart`, `attendance_model.dart`, `quiz_result_model.dart`).

## Persiapan dan menjalankan aplikasi

1. Pastikan Flutter SDK terpasang dan terkonfigurasi untuk platform target (Android/iOS/Windows).
2. Install dependensi:

```bash
flutter pub get
```

3. Jalankan aplikasi pada emulator atau perangkat:

```bash
flutter run
```

## Konfigurasi API

API key disimpan di `assets/.env`. Contoh isi file:

```
API_TOKEN=your_api_key_here
```

Pastikan `pubspec.yaml` sudah mencantumkan `assets/.env` pada bagian `flutter.assets`.

## Catatan teknis

- API: pemanggilan menggunakan HTTP client yang di-reuse, dengan cache singkat dan deduplikasi request untuk mengurangi panggilan berulang.
- Penyimpanan: catatan dan riwayat disimpan menggunakan `shared_preferences` dengan batas jumlah entri dan pembersihan otomatis untuk menghemat ruang.
- State management: menggunakan `get` (GetX) untuk kemudahan pengelolaan state dan navigasi.

## Perluasan dan pengembangan

- Menambah kategori kuis atau menyesuaikan limit pertanyaan.
- Mengganti penyimpanan lokal dengan database ringan (mis. sqflite) untuk dataset yang lebih besar.
- Menambah autentikasi dan server-side storage untuk sinkronisasi lintas perangkat.

## Lisensi

Ini adalah proyek pribadi/eksperimen.
