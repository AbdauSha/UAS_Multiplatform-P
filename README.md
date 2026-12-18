# UAS Journal

Aplikasi jurnal lokal multiplatform yang dikembangkan dengan Flutter dan Dart.

## Fitur

- Membuat, mengubah, menghapus, dan mencari catatan.
- Mengelompokkan catatan ke kategori **Pribadi**, **Kuliah**, dan **Ide**.
- Menandai catatan sebagai favorit dan memfilter daftar berdasarkan kategori atau favorit.
- Mengambil foto melalui kamera atau memilih foto dari galeri sebagai lampiran catatan.
- Menampilkan ringkasan jumlah catatan, pengingat singkat, dan tema terang/gelap.

## Penyimpanan dan proses asynchronous

- **SQLite (`sqflite`)** menyimpan catatan, kategori, status favorit, serta lokasi foto. Database versi 3 menambahkan kolom tanpa menghapus catatan dari versi sebelumnya.
- **SharedPreferences** menyimpan pilihan tema.
- Pembacaan, penulisan, penghapusan, pemilihan foto, dan penyalinan foto menggunakan `Future`/`async`/`await`. UI menampilkan indikator saat memuat atau menyimpan dan pesan saat terjadi kegagalan.
- File foto disalin ke direktori dokumen aplikasi sebelum path-nya ditulis ke SQLite. Menghapus catatan juga menghapus lampirannya.

## Menjalankan aplikasi

```sh
flutter pub get
flutter run
```

Pada iOS, aplikasi meminta izin kamera atau pustaka foto saat fitur dipakai. Pesan penggunaan izin tersedia di `ios/Runner/Info.plist`. Android menggunakan alur permission yang disediakan plugin `image_picker`.

## Pengujian

Jalankan pemeriksaan source dan test dengan:

```sh
flutter analyze lib test
flutter test test
```

Test otomatis mencakup pemetaan data catatan lama/baru dan filter pencarian/kategori. Sebelum pengumpulan, lakukan juga uji manual pada perangkat atau emulator:

1. Tambah catatan tanpa foto dan pastikan catatan muncul kembali setelah aplikasi dibuka ulang.
2. Tambah catatan memakai kamera dan galeri; pastikan gambar tetap muncul setelah aplikasi dimulai ulang.
3. Tolak izin kamera/galeri dan pastikan aplikasi menampilkan pesan serta tetap dapat digunakan.
4. Ubah kategori, favorit, dan isi catatan; lalu coba cari catatan dan gunakan filter kategori/favorit.
5. Hapus catatan berlampiran dan pastikan catatan hilang dari daftar.
6. Ganti tema, tutup aplikasi, lalu buka kembali untuk memastikan pilihan tema tersimpan.

Untuk laporan PDF, sertakan tangkapan layar alur kamera/galeri, dialog izin, daftar catatan dengan foto, kategori/favorit, serta hasil test dan perangkat yang digunakan.
# UAS_Multiplatform-P
