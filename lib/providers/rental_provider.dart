
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/data_dummy.dart';
import '../models/models.dart';

const Set<StatusPesanan> statusAktif = {
  StatusPesanan.menunggu,
  StatusPesanan.dikonfirmasi,
};

class RentalProvider extends ChangeNotifier {
  final List<Perlengkapan> _daftarAlat = List.of(dataAlat);
  final List<Pesanan> _daftarPesanan = [];

  String? _emailAktif;
  Future<void> _saveQueue = Future<void>.value();

  String _kataKunci = '';
  KategoriAlat? _kategoriAktif;

  List<Perlengkapan> get daftarAlat =>
      List.unmodifiable(_daftarAlat);

  List<Pesanan> get daftarPesanan =>
      List.unmodifiable(_daftarPesanan);

  KategoriAlat? get kategoriAktif => _kategoriAktif;

  // Memuat pesanan milik akun yang berhasil login.
  Future<void> muatPesananUntukPengguna(String email) async {
    _emailAktif = email.trim().toLowerCase();
    _daftarPesanan.clear();

    final prefs = await SharedPreferences.getInstance();
    final key = _kunciPesanan(_emailAktif!);
    final jsonString = prefs.getString(key);

    if (jsonString != null) {
      try {
        final List<dynamic> data = jsonDecode(jsonString);

        for (final item in data) {
          final map = Map<String, dynamic>.from(item);

          final alat = _daftarAlat.where(
            (a) => a.id == map['alatId'],
          );

          // Abaikan pesanan jika barang sudah tidak tersedia
          // di katalog aplikasi.
          if (alat.isEmpty) continue;

          final status = StatusPesanan.values.firstWhere(
            (s) => s.name == map['status'],
            orElse: () => StatusPesanan.menunggu,
          );

          _daftarPesanan.add(
            Pesanan(
              id: map['id'],
              alat: alat.first,
              tanggalMulai: DateTime.parse(map['tanggalMulai']),
              tanggalSelesai: DateTime.parse(map['tanggalSelesai']),
              jumlah: map['jumlah'],
              catatan: map['catatan'],
              status: status,
            ),
          );
        }
      } catch (e) {
        debugPrint('Gagal membaca riwayat pesanan: $e');
      }
    }

    notifyListeners();
  }

  String _kunciPesanan(String email) {
    return 'outdoorrent_orders_$email';
  }

  // Menyimpan salinan data agar setiap perubahan ikut tersimpan.
  void _jadwalkanSimpan() {
    final email = _emailAktif;
    if (email == null) return;

    final key = _kunciPesanan(email);

    final data = _daftarPesanan.map((p) {
      return {
        'id': p.id,
        'alatId': p.alat.id,
        'tanggalMulai': p.tanggalMulai.toIso8601String(),
        'tanggalSelesai': p.tanggalSelesai.toIso8601String(),
        'jumlah': p.jumlah,
        'catatan': p.catatan,
        'status': p.status.name,
      };
    }).toList();

    final jsonString = jsonEncode(data);

    _saveQueue = _saveQueue.then((_) async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(key, jsonString);
    }).catchError((e) {
      debugPrint('Gagal menyimpan riwayat pesanan: $e');
    });
  }

  // Mengakhiri sesi pesanan tanpa menghapus data tersimpan.
  void akhiriSesi() {
    _emailAktif = null;
    _daftarPesanan.clear();
    notifyListeners();
  }

  List<Perlengkapan> get alatTerfilter => _daftarAlat.where((alat) {
    final cocokKategori =
        _kategoriAktif == null || alat.kategori == _kategoriAktif;
    final cocokNama =
        alat.nama.toLowerCase().contains(_kataKunci.toLowerCase());

    return cocokKategori && cocokNama;
  }).toList();

  void setKataKunci(String nilai) {
    _kataKunci = nilai;
    notifyListeners();
  }

  void setKategori(KategoriAlat? kategori) {
    _kategoriAktif = kategori;
    notifyListeners();
  }

  int stokTersedia(
    Perlengkapan alat,
    DateTime mulai,
    DateTime selesai, {
    String? kecualiId,
  }) {
    final terpakai = _daftarPesanan
        .where((p) =>
            p.alat.id == alat.id &&
            p.id != kecualiId &&
            statusAktif.contains(p.status))
        .where((p) =>
            !(selesai.isBefore(p.tanggalMulai) ||
                mulai.isAfter(p.tanggalSelesai)))
        .fold<int>(0, (total, p) => total + p.jumlah);

    return alat.stok - terpakai;
  }

  String? buatPesanan({
    required Perlengkapan alat,
    required DateTime? mulai,
    required DateTime? selesai,
    required int jumlah,
    String? catatan,
  }) {
    if (_emailAktif == null) {
      return 'Silakan login terlebih dahulu';
    }

    if (mulai == null || selesai == null) {
      return 'Tanggal mulai dan selesai wajib diisi';
    }

    if (selesai.isBefore(mulai)) {
      return 'Tanggal selesai tidak boleh sebelum tanggal mulai';
    }

    if (jumlah < 1) return 'Jumlah minimal 1';

    if (stokTersedia(alat, mulai, selesai) < jumlah) {
      return 'Stok tidak mencukupi pada tanggal tersebut';
    }

    _daftarPesanan.add(
      Pesanan(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        alat: alat,
        tanggalMulai: mulai,
        tanggalSelesai: selesai,
        jumlah: jumlah,
        catatan: catatan,
      ),
    );

    _jadwalkanSimpan();
    notifyListeners();
    return null;
  }

  String? ubahPesanan({
    required String id,
    required Perlengkapan alat,
    required DateTime? mulai,
    required DateTime? selesai,
    required int jumlah,
    String? catatan,
  }) {
    final index = _daftarPesanan.indexWhere((p) => p.id == id);

    if (index < 0) return 'Pesanan tidak ditemukan';
    if (mulai == null || selesai == null) {
      return 'Tanggal mulai dan selesai wajib diisi';
    }
    if (selesai.isBefore(mulai)) {
      return 'Tanggal selesai tidak boleh sebelum tanggal mulai';
    }
    if (jumlah < 1) return 'Jumlah minimal 1';

    if (stokTersedia(alat, mulai, selesai, kecualiId: id) < jumlah) {
      return 'Stok tidak mencukupi pada tanggal tersebut';
    }

    final old = _daftarPesanan[index];

    _daftarPesanan[index] = Pesanan(
      id: old.id,
      alat: alat,
      tanggalMulai: mulai,
      tanggalSelesai: selesai,
      jumlah: jumlah,
      catatan: catatan,
      status: old.status,
    );

    _jadwalkanSimpan();
    notifyListeners();
    return null;
  }

  void batalkanPesanan(String id) {
    final index = _daftarPesanan.indexWhere((p) => p.id == id);
    if (index < 0) return;

    _daftarPesanan[index].status = StatusPesanan.dibatalkan;

    _jadwalkanSimpan();
    notifyListeners();
  }

  void hapusPesanan(String id) {
    _daftarPesanan.removeWhere((p) => p.id == id);

    _jadwalkanSimpan();
    notifyListeners();
  }
}
