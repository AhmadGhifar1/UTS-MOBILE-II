
import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/models.dart';

class AuthProvider extends ChangeNotifier {
  static const String _storageKey = 'outdoorrent_users';

  final List<Pengguna> _pengguna = [];
  final Map<String, String> _saltPengguna = {};
  final Map<String, String> _hashPassword = {};

  Pengguna? _aktif;

  Pengguna? get penggunaAktif => _aktif;

  // Membaca akun yang tersimpan ketika aplikasi dimulai.
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_storageKey);

    if (data == null) return;

    final List<dynamic> decoded = jsonDecode(data);

    _pengguna.clear();
    _saltPengguna.clear();
    _hashPassword.clear();

    for (final item in decoded) {
      final map = Map<String, dynamic>.from(item);

      final user = Pengguna(
        nama: map['nama'],
        email: map['email'],
        password: '',
      );

      _pengguna.add(user);
      _saltPengguna[user.email] = map['salt'];
      _hashPassword[user.email] = map['passwordHash'];
    }
  }

  String _buatHash(String password, String salt) {
    return sha256.convert(utf8.encode('$salt:$password')).toString();
  }

  String _buatSalt() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    return base64UrlEncode(bytes);
  }

  Future<void> _simpanAkun() async {
    final prefs = await SharedPreferences.getInstance();

    final data = _pengguna.map((user) {
      return {
        'nama': user.nama,
        'email': user.email,
        'salt': _saltPengguna[user.email],
        'passwordHash': _hashPassword[user.email],
      };
    }).toList();

    await prefs.setString(_storageKey, jsonEncode(data));
  }

  Future<String?> daftar(
    String nama,
    String email,
    String password,
  ) async {
    final normalizedEmail = email.trim().toLowerCase();

    if (_pengguna.any((u) => u.email == normalizedEmail)) {
      return 'Email sudah terdaftar';
    }

    final salt = _buatSalt();

    final user = Pengguna(
      nama: nama.trim(),
      email: normalizedEmail,
      password: '',
    );

    _pengguna.add(user);
    _saltPengguna[normalizedEmail] = salt;
    _hashPassword[normalizedEmail] = _buatHash(password, salt);

    await _simpanAkun();

    notifyListeners();
    return null;
  }

  Future<String?> masuk(String email, String password) async {
    final normalizedEmail = email.trim().toLowerCase();

    final user = _pengguna.where(
      (u) => u.email == normalizedEmail,
    );

    if (user.isEmpty) {
      return 'Email atau password salah';
    }

    final salt = _saltPengguna[normalizedEmail];
    final savedHash = _hashPassword[normalizedEmail];

    if (salt == null || savedHash == null ||
        _buatHash(password, salt) != savedHash) {
      return 'Email atau password salah';
    }

    _aktif = user.first;
    notifyListeners();

    return null;
  }

  void keluar() {
    _aktif = null;
    notifyListeners();
  }
}
