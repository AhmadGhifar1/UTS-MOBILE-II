import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/models.dart';
import '../providers/auth_provider.dart';
import '../providers/rental_provider.dart';

const Color brandGreen = Color(0xFF2E7D32);
final NumberFormat rupiah = NumberFormat.currency(
  locale: 'id_ID',
  symbol: 'Rp ',
  decimalDigits: 0,
);
String tanggal(DateTime date) =>
    DateFormat('dd MMM yyyy', 'id_ID').format(date);

String? validasiEmail(String? nilai) {
  if (nilai == null || nilai.trim().isEmpty) return 'Email wajib diisi';
  final pola = RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$');
  if (!pola.hasMatch(nilai.trim())) return 'Format email tidak valid';
  return null;
}

String? validasiPassword(String? nilai) {
  if (nilai == null || nilai.isEmpty) return 'Password wajib diisi';
  if (nilai.length < 6) return 'Password minimal 6 karakter';
  return null;
}

void pesan(BuildContext context, String text) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _masuk() async {
    if (!_formKey.currentState!.validate()) return;

    final email = _email.text.trim().toLowerCase();

    final error = await context.read<AuthProvider>().masuk(
          email,
          _password.text,
        );

    if (!mounted) return;

    if (error != null) {
      pesan(context, error);
      return;
    }

    // Muat riwayat pesanan milik akun yang login.
    await context.read<RentalProvider>().muatPesananUntukPengguna(email);

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const MainShell()),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Form(
                  key: _formKey,
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 24),
                        const CircleAvatar(
                            radius: 42,
                            backgroundColor: Color(0xFFE2F0E2),
                            child: Icon(Icons.terrain,
                                color: brandGreen, size: 48)),
                        const SizedBox(height: 18),
                        const Text('OutdoorRent',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                fontSize: 30,
                                fontWeight: FontWeight.bold,
                                color: brandGreen)),
                        const SizedBox(height: 6),
                        const Text('Sewa perlengkapan outdoor dengan mudah',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.black54)),
                        const SizedBox(height: 34),
                        const Text('Selamat datang!',
                            style: TextStyle(
                                fontSize: 22, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 18),
                        TextFormField(
                            controller: _email,
                            keyboardType: TextInputType.emailAddress,
                            decoration: const InputDecoration(
                                labelText: 'Email',
                                prefixIcon: Icon(Icons.email_outlined)),
                            validator: validasiEmail),
                        const SizedBox(height: 14),
                        TextFormField(
                            controller: _password,
                            obscureText: _obscure,
                            decoration: InputDecoration(
                              labelText: 'Password',
                              prefixIcon: const Icon(Icons.lock_outline),
                              suffixIcon: IconButton(
                                  icon: Icon(_obscure
                                      ? Icons.visibility
                                      : Icons.visibility_off),
                                  onPressed: () =>
                                      setState(() => _obscure = !_obscure)),
                            ),
                            validator: validasiPassword),
                        const SizedBox(height: 22),
                        FilledButton(
                            onPressed: _masuk,
                            style: FilledButton.styleFrom(
                                backgroundColor: brandGreen,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 16)),
                            child: const Text('MASUK')),
                        TextButton(
                            onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => const RegisterScreen())),
                            child: const Text(
                                'Belum punya akun? Daftar sekarang')),
                        const SizedBox(height: 12),
                        const Text(
                            'Buat akun terlebih dahulu untuk mulai menyewa.',
                            textAlign: TextAlign.center,
                            style:
                                TextStyle(color: Colors.black45, fontSize: 12)),
                      ]),
                ),
              ),
            ),
          ),
        ),
      );
}

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nama = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _nama.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _daftar() async {
    if (!_formKey.currentState!.validate()) return;

    final error = await context.read<AuthProvider>().daftar(
          _nama.text,
          _email.text,
          _password.text,
        );

    if (!mounted) return;

    if (error != null) {
      pesan(context, error);
      return;
    }

    pesan(context, 'Registrasi berhasil. Silakan masuk.');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Registrasi')),
        body: SafeArea(
            child: Center(
                child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Form(
                key: _formKey,
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Icon(Icons.person_add_alt_1,
                          color: brandGreen, size: 64),
                      const SizedBox(height: 18),
                      const Text('Buat Akun OutdoorRent',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontSize: 23, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 24),
                      TextFormField(
                          controller: _nama,
                          decoration: const InputDecoration(
                              labelText: 'Nama lengkap',
                              prefixIcon: Icon(Icons.person)),
                          validator: (v) => v == null || v.trim().isEmpty
                              ? 'Nama wajib diisi'
                              : null),
                      const SizedBox(height: 14),
                      TextFormField(
                          controller: _email,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                              labelText: 'Email',
                              prefixIcon: Icon(Icons.email_outlined)),
                          validator: validasiEmail),
                      const SizedBox(height: 14),
                      TextFormField(
                          controller: _password,
                          obscureText: true,
                          decoration: const InputDecoration(
                              labelText: 'Password',
                              prefixIcon: Icon(Icons.lock_outline)),
                          validator: validasiPassword),
                      const SizedBox(height: 22),
                      FilledButton(
                          onPressed: _daftar, child: const Text('DAFTAR')),
                    ])),
          ),
        ))),
      );
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;
  @override
  Widget build(BuildContext context) {
    const pages = [HomeScreen(), HistoryScreen(), ProfileScreen()];
    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Beranda'),
          NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined),
              selectedIcon: Icon(Icons.receipt_long),
              label: 'Riwayat'),
          NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Profil'),
        ],
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().penggunaAktif;
    final rental = context.watch<RentalProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('OutdoorRent'), actions: [
        IconButton(
            onPressed: () =>
                pesan(context, 'Selamat beraktivitas di alam terbuka!'),
            icon: const Icon(Icons.notifications_none)),
      ]),
      body: Column(children: [
        Padding(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 14),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                  color: brandGreen, borderRadius: BorderRadius.circular(22)),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Halo, ${user?.nama ?? 'Penyewa'} 👋',
                        style: const TextStyle(color: Colors.white70)),
                    const SizedBox(height: 8),
                    const Text('Siap menjelajah alam?',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold)),
                    const SizedBox(height: 5),
                    const Text(
                        'Temukan perlengkapan outdoor untuk petualanganmu.',
                        style: TextStyle(color: Colors.white)),
                  ]),
            )),
        Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: TextField(
              onChanged: rental.setKataKunci,
              decoration: const InputDecoration(
                  hintText: 'Cari perlengkapan...',
                  prefixIcon: Icon(Icons.search)),
            )),
        const SizedBox(height: 12),
        SizedBox(
            height: 42,
            child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                children: [
                  _filterChip(context, 'Semua', null, rental.kategoriAktif),
                  ...KategoriAlat.values.map((k) => _filterChip(
                      context, labelKategori[k]!, k, rental.kategoriAktif)),
                ])),
        const Padding(
            padding: EdgeInsets.fromLTRB(18, 14, 18, 8),
            child: Row(children: [
              Text('Perlengkapan tersedia',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              Spacer(),
              Text('Pilih perlengkapan',
                  style: TextStyle(color: Colors.black45, fontSize: 12))
            ])),
        Expanded(
            child: rental.alatTerfilter.isEmpty
                ? const Center(child: Text('Perlengkapan tidak ditemukan'))
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
                    itemCount: rental.alatTerfilter.length,
                    itemBuilder: (context, i) =>
                        ItemCard(alat: rental.alatTerfilter[i]))),
      ]),
    );
  }

  Widget _filterChip(BuildContext context, String label, KategoriAlat? value,
          KategoriAlat? active) =>
      Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: ChoiceChip(
              label: Text(label),
              selected: active == value,
              onSelected: (_) =>
                  context.read<RentalProvider>().setKategori(value)));
}

class ItemCard extends StatelessWidget {
  final Perlengkapan alat;
  const ItemCard({super.key, required this.alat});
  @override
  Widget build(BuildContext context) => Card(
        color: Colors.white,
        elevation: 0,
        margin: const EdgeInsets.symmetric(vertical: 6),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Color(0xFFE6ECE4))),
        child: ListTile(
          contentPadding: const EdgeInsets.all(12),
          leading: CircleAvatar(
              radius: 28,
              backgroundColor: const Color(0xFFEAF3E8),
              child: Text(alat.emoji, style: const TextStyle(fontSize: 25))),
          title: Text(alat.nama,
              style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Padding(
              padding: const EdgeInsets.only(top: 5),
              child: Text(
                  '${alat.namaKategori} • ${alat.lokasi}\n${rupiah.format(alat.hargaPerHari)} / hari',
                  style: const TextStyle(height: 1.5))),
          isThreeLine: true,
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => DetailScreen(alat: alat))),
        ),
      );
}

class DetailScreen extends StatelessWidget {
  final Perlengkapan alat;
  const DetailScreen({super.key, required this.alat});
  @override
  Widget build(BuildContext context) {
    final stok = context
        .watch<RentalProvider>()
        .daftarAlat
        .firstWhere((a) => a.id == alat.id)
        .stok;
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Perlengkapan')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Container(
            height: 190,
            decoration: BoxDecoration(
                color: const Color(0xFFE5F0E3),
                borderRadius: BorderRadius.circular(24)),
            child: Center(
                child: Text(alat.emoji, style: const TextStyle(fontSize: 90)))),
        const SizedBox(height: 20),
        Text(alat.nama,
            style: const TextStyle(fontSize: 25, fontWeight: FontWeight.bold)),
        Text(alat.namaKategori, style: const TextStyle(color: brandGreen)),
        const SizedBox(height: 14),
        Text('${rupiah.format(alat.hargaPerHari)} / hari',
            style: const TextStyle(
                fontSize: 21, fontWeight: FontWeight.bold, color: brandGreen)),
        const Divider(height: 30),
        _info(Icons.location_on_outlined, 'Lokasi', alat.lokasi),
        _info(Icons.verified_outlined, 'Kondisi', alat.kondisi),
        _info(Icons.inventory_2_outlined, 'Stok tersedia', '$stok unit'),
        const SizedBox(height: 12),
        const Text('Deskripsi',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
        const SizedBox(height: 6),
        Text(alat.deskripsi ?? 'Belum ada deskripsi.'),
        const SizedBox(height: 28),
        FilledButton.icon(
          onPressed: stok < 1
              ? null
              : () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => BookingScreen(alat: alat))),
          icon: const Icon(Icons.calendar_month),
          label: const Text('SEWA SEKARANG'),
          style: FilledButton.styleFrom(padding: const EdgeInsets.all(16)),
        ),
      ]),
    );
  }

  Widget _info(IconData icon, String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(children: [
          Icon(icon, color: brandGreen),
          const SizedBox(width: 12),
          Text('$label: ', style: const TextStyle(fontWeight: FontWeight.w600)),
          Expanded(child: Text(value))
        ]),
      );
}

class BookingScreen extends StatefulWidget {
  final Perlengkapan alat;
  final Pesanan? pesanan;
  const BookingScreen({super.key, required this.alat, this.pesanan});
  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  DateTime? _mulai;
  DateTime? _selesai;
  int _jumlah = 1;
  final _catatan = TextEditingController();

  bool get _edit => widget.pesanan != null;
  @override
  void initState() {
    super.initState();
    final p = widget.pesanan;
    if (p != null) {
      _mulai = p.tanggalMulai;
      _selesai = p.tanggalSelesai;
      _jumlah = p.jumlah;
      _catatan.text = p.catatan ?? '';
    }
  }

  @override
  void dispose() {
    _catatan.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggal({required bool awal}) async {
  final now = DateTime.now();

  final initial = (awal ? _mulai : _selesai) ?? now;

  final hasil = await showDatePicker(
    context: context,
    initialDate: initial.isBefore(
      DateTime(now.year, now.month, now.day),
    )
        ? now
        : initial,
    firstDate: DateTime(now.year, now.month, now.day),
    lastDate: DateTime.now().add(
      const Duration(days: 365),
    ),
  );

  if (!mounted) return;

  if (hasil != null) {
    setState(() {
      if (awal) {
        _mulai = hasil;
      } else {
        _selesai = hasil;
      }
    });
  }
}

  int get _durasi =>
      _mulai != null && _selesai != null && !_selesai!.isBefore(_mulai!)
          ? _selesai!.difference(_mulai!).inDays + 1
          : 0;
  int get _total => widget.alat.hargaPerHari * _jumlah * _durasi;

  void _ajukan() {
    final error = _edit
        ? context.read<RentalProvider>().ubahPesanan(
            id: widget.pesanan!.id,
            alat: widget.alat,
            mulai: _mulai,
            selesai: _selesai,
            jumlah: _jumlah,
            catatan: _catatan.text.trim().isEmpty ? null : _catatan.text.trim())
        : context.read<RentalProvider>().buatPesanan(
            alat: widget.alat,
            mulai: _mulai,
            selesai: _selesai,
            jumlah: _jumlah,
            catatan:
                _catatan.text.trim().isEmpty ? null : _catatan.text.trim());
    if (error != null) {
      pesan(context, error);
      return;
    }
    pesan(context,
        _edit ? 'Pesanan berhasil diperbarui' : 'Pesanan berhasil diajukan');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(_edit ? 'Edit Pesanan' : 'Form Pemesanan')),
        body: ListView(padding: const EdgeInsets.all(20), children: [
          Card(
              child: ListTile(
                  leading: Text(widget.alat.emoji,
                      style: const TextStyle(fontSize: 32)),
                  title: Text(widget.alat.nama,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(
                      '${rupiah.format(widget.alat.hargaPerHari)} / hari'))),
          const SizedBox(height: 18),
          const Text('Tanggal penyewaan',
              style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          OutlinedButton.icon(
              onPressed: () => _pilihTanggal(awal: true),
              icon: const Icon(Icons.calendar_today),
              label: Text(_mulai == null
                  ? 'Pilih tanggal mulai'
                  : 'Mulai: ${tanggal(_mulai!)}')),
          OutlinedButton.icon(
              onPressed: () => _pilihTanggal(awal: false),
              icon: const Icon(Icons.event),
              label: Text(_selesai == null
                  ? 'Pilih tanggal selesai'
                  : 'Selesai: ${tanggal(_selesai!)}')),
          const SizedBox(height: 18),
          const Text('Jumlah unit',
              style: TextStyle(fontWeight: FontWeight.bold)),
          Row(children: [
            IconButton(
                onPressed: _jumlah > 1 ? () => setState(() => _jumlah--) : null,
                icon: const Icon(Icons.remove_circle_outline)),
            Text('$_jumlah unit',
                style:
                    const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            IconButton(
                onPressed: () => setState(() => _jumlah++),
                icon: const Icon(Icons.add_circle_outline)),
          ]),
          const SizedBox(height: 10),
          TextField(
              controller: _catatan,
              maxLines: 3,
              decoration: const InputDecoration(
                  labelText: 'Catatan (opsional)', alignLabelWithHint: true)),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
                color: const Color(0xFFEAF3E8),
                borderRadius: BorderRadius.circular(16)),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Ringkasan biaya',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text('Durasi: ${_durasi == 0 ? '-' : '$_durasi hari'}'),
              Text(
                  'Rumus: ${rupiah.format(widget.alat.hargaPerHari)} × $_jumlah × $_durasi'),
              const Divider(),
              Row(children: [
                const Text('Total',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                const Spacer(),
                Text(rupiah.format(_total),
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                        color: brandGreen))
              ]),
            ]),
          ),
          const SizedBox(height: 22),
          FilledButton(
              onPressed: _ajukan,
              style: FilledButton.styleFrom(padding: const EdgeInsets.all(16)),
              child: Text(_edit ? 'SIMPAN PERUBAHAN' : 'AJUKAN PESANAN')),
        ]),
      );
}

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final orders =
        context.watch<RentalProvider>().daftarPesanan.reversed.toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Pesanan')),
      body: orders.isEmpty
          ? const Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.receipt_long_outlined,
                  size: 60, color: Colors.black26),
              SizedBox(height: 12),
              Text('Belum ada pesanan'),
              Text('Pesanan yang kamu buat akan tampil di sini.',
                  style: TextStyle(color: Colors.black45)),
            ]))
          : ListView.builder(
              padding: const EdgeInsets.all(14),
              itemCount: orders.length,
              itemBuilder: (context, i) => OrderCard(pesanan: orders[i])),
    );
  }
}

class OrderCard extends StatelessWidget {
  final Pesanan pesanan;
  const OrderCard({super.key, required this.pesanan});
  @override
  Widget build(BuildContext context) {
    final p = pesanan;
    final canEdit = p.status == StatusPesanan.menunggu;
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Text(p.alat.emoji, style: const TextStyle(fontSize: 28)),
                const SizedBox(width: 10),
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text(p.alat.nama,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16)),
                      Text(
                          '${tanggal(p.tanggalMulai)} - ${tanggal(p.tanggalSelesai)}',
                          style: const TextStyle(
                              color: Colors.black54, fontSize: 12)),
                    ])),
                _statusBadge(p.status),
              ]),
              const Divider(height: 22),
              Text('${p.jumlah} unit • ${p.durasi} hari'),
              const SizedBox(height: 4),
              Text(rupiah.format(p.totalBiaya),
                  style: const TextStyle(
                      color: brandGreen,
                      fontWeight: FontWeight.bold,
                      fontSize: 18)),
              if (p.catatan != null && p.catatan!.isNotEmpty) ...[
                const SizedBox(height: 5),
                Text('Catatan: ${p.catatan}'),
              ],
              const SizedBox(height: 10),
              Wrap(spacing: 8, runSpacing: 4, children: [
                if (canEdit)
                  OutlinedButton.icon(
                      onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) =>
                                  BookingScreen(alat: p.alat, pesanan: p))),
                      icon: const Icon(Icons.edit_outlined, size: 17),
                      label: const Text('Ubah')),
                if (canEdit)
                  OutlinedButton.icon(
                      onPressed: () => _konfirmasi(
                          context,
                          'Batalkan pesanan ini?',
                          () => context
                              .read<RentalProvider>()
                              .batalkanPesanan(p.id)),
                      icon: const Icon(Icons.cancel_outlined, size: 17),
                      label: const Text('Batalkan')),
                TextButton.icon(
                    onPressed: () => _konfirmasi(
                        context,
                        'Hapus pesanan dari riwayat?',
                        () =>
                            context.read<RentalProvider>().hapusPesanan(p.id)),
                    icon: const Icon(Icons.delete_outline, size: 17),
                    label: const Text('Hapus')),
              ]),
            ],
          )),
    );
  }

  Widget _statusBadge(StatusPesanan status) {
    final label = switch (status) {
      StatusPesanan.menunggu => 'Menunggu',
      StatusPesanan.dikonfirmasi => 'Dikonfirmasi',
      StatusPesanan.selesai => 'Selesai',
      StatusPesanan.dibatalkan => 'Dibatalkan',
    };
    final color = status == StatusPesanan.dibatalkan ? Colors.red : brandGreen;
    return Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(
            color: color.withValues(alpha: .10),
            borderRadius: BorderRadius.circular(20)),
        child: Text(label,
            style: TextStyle(
                color: color, fontSize: 11, fontWeight: FontWeight.bold)));
  }

  void _konfirmasi(BuildContext context, String title, VoidCallback action) {
    showDialog(
        context: context,
        builder: (dialogContext) => AlertDialog(
              title: const Text('Konfirmasi'),
              content: Text(title),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(dialogContext),
                    child: const Text('Kembali')),
                FilledButton(
                    onPressed: () {
                      action();
                      Navigator.pop(dialogContext);
                    },
                    child: const Text('Ya, lanjutkan')),
              ],
            ));
  }
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().penggunaAktif;
    final count = context.watch<RentalProvider>().daftarPesanan.length;
    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        const SizedBox(height: 20),
        const CircleAvatar(
            radius: 42,
            backgroundColor: Color(0xFFE2F0E2),
            child: Icon(Icons.person, size: 48, color: brandGreen)),
        const SizedBox(height: 14),
        Text(user?.nama ?? '-',
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 21)),
        Text(user?.email ?? '-',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.black54)),
        const SizedBox(height: 24),
        Card(
            child: ListTile(
                leading: const Icon(Icons.receipt_long, color: brandGreen),
                title: const Text('Total pesanan'),
                trailing: Text('$count'))),
        const SizedBox(height: 20),
        const Card(
            child: ListTile(
                leading: Icon(Icons.info_outline, color: brandGreen),
                title: Text('Tentang OutdoorRent'),
                subtitle: Text(
                    'Aplikasi penyewaan perlengkapan outdoor. Proyek UTS Pemrograman Mobile II.'))),
        const SizedBox(height: 24),
        OutlinedButton.icon(
          onPressed: () {
            context.read<RentalProvider>().akhiriSesi();
            context.read<AuthProvider>().keluar();
            Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false);
          },
          icon: const Icon(Icons.logout),
          label: const Text('KELUAR'),
          style: OutlinedButton.styleFrom(
              foregroundColor: Colors.red, padding: const EdgeInsets.all(15)),
        ),
      ]),
    );
  }
}
