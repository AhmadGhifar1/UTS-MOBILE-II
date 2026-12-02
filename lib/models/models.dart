enum KategoriAlat { tenda, carrier, kompor, sleepingBag, trekkingPole }

enum StatusPesanan { menunggu, dikonfirmasi, selesai, dibatalkan }

const Map<KategoriAlat, String> labelKategori = {
  KategoriAlat.tenda: 'Tenda',
  KategoriAlat.carrier: 'Carrier',
  KategoriAlat.kompor: 'Kompor Portable',
  KategoriAlat.sleepingBag: 'Sleeping Bag',
  KategoriAlat.trekkingPole: 'Trekking Pole',
};

class Perlengkapan {
  final String id;
  final String nama;
  final KategoriAlat kategori;
  final int hargaPerHari;
  final String lokasi;
  final String kondisi;
  final String? deskripsi;
  final int stok;
  final String emoji;

  const Perlengkapan({
    required this.id,
    required this.nama,
    required this.kategori,
    required this.hargaPerHari,
    required this.lokasi,
    required this.kondisi,
    this.deskripsi,
    this.stok = 1,
    this.emoji = '🎒',
  });

  String get namaKategori => labelKategori[kategori] ?? 'Lainnya';
}

class Pengguna {
  final String nama;
  final String email;
  final String password;

  const Pengguna({
    required this.nama,
    required this.email,
    required this.password,
  });
}

class Pesanan {
  final String id;
  final Perlengkapan alat;
  final DateTime tanggalMulai;
  final DateTime tanggalSelesai;
  final int jumlah;
  final String? catatan;
  StatusPesanan status;

  Pesanan({
    required this.id,
    required this.alat,
    required this.tanggalMulai,
    required this.tanggalSelesai,
    required this.jumlah,
    this.catatan,
    this.status = StatusPesanan.menunggu,
  });

  int get durasi => tanggalSelesai.difference(tanggalMulai).inDays + 1;
  int get totalBiaya => alat.hargaPerHari * jumlah * durasi;
}
