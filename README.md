# OutdoorRent – Flutter

Aplikasi penyewaan perlengkapan outdoor untuk UTS Pemrograman Mobile II.

## Fitur
1. Registrasi dan login dengan validasi email serta password minimal 6 karakter.
2. Katalog perlengkapan dengan pencarian dan filter kategori.
3. Detail barang dan pemesanan dengan pemilihan tanggal, jumlah, validasi stok, dan kalkulasi biaya.
4. Riwayat pesanan: ubah, batalkan, dan hapus.

## Teknologi
- Flutter dan Dart
- Provider (`ChangeNotifier`) untuk state management
- Navigator untuk navigasi
- List, Map, Set, Enum, OOP dan null-safety
- `intl` untuk format tanggal dan rupiah

## Menjalankan proyek
1. Instal Flutter SDK dan Android Studio.
2. Ekstrak ZIP ini.
3. Buka folder `OutdoorRent` melalui Android Studio atau VS Code.
4. Jalankan:
   ```bash
   flutter pub get
   flutter create .
   flutter run
   ```
   Perintah `flutter create .` membuat folder platform Android/iOS bawaan Flutter jika belum tersedia.
5. Buat akun melalui halaman Registrasi, kemudian login menggunakan akun tersebut.

## Catatan data
Versi UTS ini menggunakan penyimpanan sementara di memori (List). Data akun dan pesanan akan kembali kosong ketika aplikasi dihentikan sepenuhnya. Ini mengikuti rancangan laporan yang menjelaskan penggunaan data lokal sementara, bukan Firebase/backend.

## Struktur kode
```text
lib/
├── main.dart
├── data/
│   └── data_dummy.dart
├── models/
│   └── models.dart
├── providers/
│   ├── auth_provider.dart
│   └── rental_provider.dart
└── screens/
    └── screens.dart
```

## Pengujian
Jalankan `flutter test` setelah dependency berhasil diunduh. Status pengujian manual pada laporan harus diisi setelah aplikasi benar-benar dijalankan pada emulator/perangkat.
