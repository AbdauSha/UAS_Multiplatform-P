# Notes & Journal App

Aplikasi Flutter sederhana untuk membuat dan mengelola catatan harian. Proyek ini dibuat sebagai UTS mata kuliah Multiplatform Programming.

## Fitur

- Menambahkan catatan dengan judul dan isi.
- Menampilkan daftar catatan terbaru terlebih dahulu.
- Menghapus catatan dari daftar.
- Menyimpan data catatan secara lokal menggunakan SQLite sehingga tetap tersedia setelah aplikasi dibuka kembali.
- Mengganti tema terang dan gelap; pilihan tema disimpan secara lokal.
- Menampilkan quote motivasi melalui proses asinkron dengan indikator pemuatan.

## Teknologi

- [Flutter](https://flutter.dev/) dan Material Design
- [sqflite](https://pub.dev/packages/sqflite) untuk basis data SQLite lokal
- [path](https://pub.dev/packages/path) untuk membentuk lokasi basis data
- [shared_preferences](https://pub.dev/packages/shared_preferences) untuk menyimpan preferensi tema

## Struktur Utama

```text
lib/
├── helpers/
│   └── database_helper.dart  # Inisialisasi dan operasi SQLite
├── models/
│   └── note_model.dart       # Model data catatan
└── main.dart                 # Antarmuka dan alur aplikasi
```

## Menjalankan Proyek

Pastikan Flutter SDK telah terpasang dan perangkat/emulator tersedia.

```bash
flutter pub get
flutter run
```

Untuk memeriksa konfigurasi lingkungan Flutter, jalankan:

```bash
flutter doctor
```

## Cara Menggunakan

1. Tekan tombol `+` di kanan bawah.
2. Isi **Judul** dan **Isi Catatan**, lalu tekan **Simpan**.
3. Catatan muncul pada daftar dan disimpan ke SQLite.
4. Tekan ikon tempat sampah pada sebuah catatan untuk menghapusnya.
5. Gunakan sakelar pada app bar untuk mengganti mode terang atau gelap.

## Penyimpanan Data

Basis data lokal bernama `notes.db` memiliki tabel `notes` dengan kolom `id`, `title`, `content`, dan `createdAt`. Aplikasi menyediakan operasi tambah, baca seluruh catatan, dan hapus catatan.

## Platform

Proyek Flutter ini memiliki konfigurasi untuk Android, iOS, Linux, macOS, Web, dan Windows. Dukungan operasi SQLite dapat bergantung pada ketersediaan plugin `sqflite` di platform target.
