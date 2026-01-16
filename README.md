# Motion Anime List

Aplikasi untuk browsing anime dan nyimpen favorit pake Flutter.

---

## Deskripsi

Aplikasi sederhana yang ambil data anime dari Jikan API, terus tampilin pake card yang bagus. Bisa search anime, tambah/hapus favorit, dan data favorit tersimpan di local.

---

## Fitur

- Lihat daftar top anime
- Card anime dengan gambar, judul, tipe, episode, skor
- Search anime
- Tambah/hapus favorit (pake tombol hati)
- Data favorit tersimpan lokal

---

## Teknologi

- Flutter
- GetX
- Hive
- Jikan API

---

## Struktur Folder

lib/
├── main.dart
├── models/anime.dart
├── controllers/anime_controller.dart
├── services/api_service.dart
├── services/hive_service.dart
├── widgets/anime_card.dart
└── screens/search_screen.dart

---

## Cara Run

```bash
flutter pub get
flutter run 
