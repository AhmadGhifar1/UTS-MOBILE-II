import '../models/models.dart';

const List<Perlengkapan> dataAlat = [
  Perlengkapan(
    id: 'A01', nama: 'Tenda Dome 2P', kategori: KategoriAlat.tenda,
    hargaPerHari: 50000, lokasi: 'Bandung', kondisi: 'Baik',
    deskripsi: 'Tenda kapasitas dua orang, praktis dibawa dan cocok untuk camping akhir pekan.',
    stok: 3, emoji: '⛺',
  ),
  Perlengkapan(
    id: 'A02', nama: 'Carrier 60L', kategori: KategoriAlat.carrier,
    hargaPerHari: 35000, lokasi: 'Bandung', kondisi: 'Baik',
    deskripsi: 'Tas carrier kapasitas 60 liter dengan bantalan punggung yang nyaman.',
    stok: 2, emoji: '🎒',
  ),
  Perlengkapan(
    id: 'A03', nama: 'Kompor Portable', kategori: KategoriAlat.kompor,
    hargaPerHari: 25000, lokasi: 'Bandung', kondisi: 'Sangat Baik',
    deskripsi: 'Kompor portable ringkas untuk memasak saat kegiatan luar ruang.',
    stok: 4, emoji: '🔥',
  ),
  Perlengkapan(
    id: 'A04', nama: 'Sleeping Bag', kategori: KategoriAlat.sleepingBag,
    hargaPerHari: 20000, lokasi: 'Bandung', kondisi: 'Baik',
    deskripsi: 'Kantong tidur hangat dan ringan untuk menemani istirahat di alam terbuka.',
    stok: 5, emoji: '🛏️',
  ),
  Perlengkapan(
    id: 'A05', nama: 'Trekking Pole', kategori: KategoriAlat.trekkingPole,
    hargaPerHari: 15000, lokasi: 'Bandung', kondisi: 'Baik',
    deskripsi: 'Tongkat trekking untuk membantu menjaga keseimbangan saat pendakian.',
    stok: 6, emoji: '🥾',
  ),
  Perlengkapan(
    id: 'A06', nama: 'Tenda Family 4P', kategori: KategoriAlat.tenda,
    hargaPerHari: 85000, lokasi: 'Bandung', kondisi: 'Baik',
    deskripsi: 'Tenda keluarga berkapasitas empat orang dengan ruang lebih luas.',
    stok: 2, emoji: '🏕️',
  ),
];
