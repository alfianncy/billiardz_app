import 'package:flutter/material.dart';

// ============================================================
// HALAMAN NOTIFIKASI
// Filter: Semua, Booking, Promo, Pembayaran, Turnamen
// Ketuk kartu untuk membuka detail dan menandai dibaca,
// atau "Tandai Dibaca" untuk menandai semuanya.
// ============================================================

class NotifikasiItem {
  final int id;
  final String judul;
  final String isi;
  final String waktu;
  final String kategori; // Booking, Promo, Pembayaran, Turnamen
  final IconData ikon;
  final String grup; // 'Hari Ini' atau 'Kemarin'
  bool dibaca;

  NotifikasiItem({
    required this.id,
    required this.judul,
    required this.isi,
    required this.waktu,
    required this.kategori,
    required this.ikon,
    required this.grup,
    this.dibaca = false,
  });
}

/// Data notifikasi disimpan di memori supaya status dibaca tidak hilang
/// saat pindah halaman. Halaman lain bisa menambah notifikasi lewat
/// NotifikasiStore.tambah(...).
class NotifikasiStore {
  static int _idBerikut = 100;

  static final List<NotifikasiItem> data = [
    NotifikasiItem(
      id: 1,
      judul: 'Booking Meja 01 Dikonfirmasi',
      isi: 'Sesi VIP Room A • Rasson Ox 9ft pukul 19:30 - 21:30 WIB siap dimainkan.',
      waktu: 'Baru saja',
      kategori: 'Booking',
      ikon: Icons.event_available_rounded,
      grup: 'Hari Ini',
    ),
    NotifikasiItem(
      id: 2,
      judul: 'Top Up Billiardz Pay Berhasil',
      isi: 'Saldo sebesar Rp 250.000 telah ditambahkan melalui Mandiri Virtual Account.',
      waktu: '2 jam lalu',
      kategori: 'Pembayaran',
      ikon: Icons.account_balance_wallet_outlined,
      grup: 'Hari Ini',
    ),
    NotifikasiItem(
      id: 3,
      judul: 'Midnight Cue Madness: Diskon 30%',
      isi: 'Gunakan kode BILLIARDZMIDNIGHT untuk bermain di meja VIP di atas jam 22:00 WIB.',
      waktu: '5 jam lalu',
      kategori: 'Promo',
      ikon: Icons.confirmation_number_outlined,
      grup: 'Hari Ini',
      dibaca: true,
    ),
    NotifikasiItem(
      id: 4,
      judul: 'Pendaftaran Jakarta 9-Ball Open',
      isi: 'Slot peserta hampir penuh (48/64). Segera amankan posisimu!',
      waktu: 'Kemarin, 18:20 WIB',
      kategori: 'Turnamen',
      ikon: Icons.emoji_events_outlined,
      grup: 'Kemarin',
      dibaca: true,
    ),
    NotifikasiItem(
      id: 5,
      judul: 'Pengingat Sesi Bermain Selesai',
      isi: 'Terima kasih telah bermain di Billiardz Arena Senayan Lt. 3.',
      waktu: 'Kemarin, 15:00 WIB',
      kategori: 'Booking',
      ikon: Icons.access_time_rounded,
      grup: 'Kemarin',
      dibaca: true,
    ),
  ];

  static int get belumDibaca => data.where((n) => !n.dibaca).length;

  static void tambah({
    required String judul,
    required String isi,
    required String kategori,
    required IconData ikon,
  }) {
    data.insert(
      0,
      NotifikasiItem(
        id: _idBerikut++,
        judul: judul,
        isi: isi,
        waktu: 'Baru saja',
        kategori: kategori,
        ikon: ikon,
        grup: 'Hari Ini',
      ),
    );
  }
}

class NotificationPage extends StatefulWidget {
  const NotificationPage({super.key});

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> {
  static const Color _bg = Color(0xFFFBF8FF);
  static const Color _biru = Color(0xFF0000FF);
  static const Color _kartuBaru = Color(0xFFEEEBFF);
  static const Color _garisBaru = Color(0xFFB9BAF5);
  static const Color _garis = Color(0xFFE6E4F2);
  static const Color _teksUtama = Color(0xFF14142B);
  static const Color _teksKedua = Color(0xFF6B6B80);

  static const List<String> _filter = [
    'Semua',
    'Booking',
    'Promo',
    'Pembayaran',
    'Turnamen',
  ];

  String _aktif = 'Semua';

  List<NotifikasiItem> _byGrup(String grup) {
    return NotifikasiStore.data
        .where((n) =>
            n.grup == grup && (_aktif == 'Semua' || n.kategori == _aktif))
        .toList();
  }

  void _tandaiSemua() {
    setState(() {
      for (final n in NotifikasiStore.data) {
        n.dibaca = true;
      }
    });
  }

  void _bukaDetail(NotifikasiItem n) {
    setState(() => n.dibaca = true);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: _biru,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(n.ikon, color: Colors.white, size: 24),
                  ),
                  const SizedBox(width: 12),
                  _chip(n.kategori, baru: true),
                ],
              ),
              const SizedBox(height: 16),
              Text(n.judul,
                  style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: _teksUtama)),
              const SizedBox(height: 8),
              Text(n.isi,
                  style: const TextStyle(
                      fontSize: 14.5, color: _teksKedua, height: 1.5)),
              const SizedBox(height: 12),
              Text(n.waktu,
                  style: const TextStyle(fontSize: 12.5, color: _teksKedua)),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(ctx),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _biru,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Tutup',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hariIni = _byGrup('Hari Ini');
    final kemarin = _byGrup('Kemarin');
    final belumHariIni = hariIni.where((n) => !n.dibaca).length;

    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Column(
          children: [
            _header(),
            _barFilter(),
            Expanded(
              child: (hariIni.isEmpty && kemarin.isEmpty)
                  ? _kosong()
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                      children: [
                        if (hariIni.isNotEmpty) ...[
                          _judulGrup('Hari Ini', belumHariIni),
                          for (final n in hariIni) _kartu(n),
                        ],
                        if (kemarin.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          _judulGrup('Kemarin', 0),
                          for (final n in kemarin) _kartu(n),
                        ],
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _header() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 10, 20, 6),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.arrow_back_rounded,
                color: _teksUtama, size: 28),
          ),
          const SizedBox(width: 4),
          const Expanded(
            child: Text('Notifikasi',
                style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: _teksUtama)),
          ),
          GestureDetector(
            onTap: _tandaiSemua,
            child: const Text('Tandai Dibaca',
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: _biru)),
          ),
        ],
      ),
    );
  }

  Widget _barFilter() {
    return SizedBox(
      height: 62,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
        itemCount: _filter.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (_, i) {
          final f = _filter[i];
          final aktif = f == _aktif;
          return GestureDetector(
            onTap: () => setState(() => _aktif = f),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 22),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: aktif ? _biru : Colors.white,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: aktif ? _biru : _garis),
              ),
              child: Text(f,
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: aktif ? Colors.white : _teksUtama)),
            ),
          );
        },
      ),
    );
  }

  Widget _judulGrup(String teks, int belumDibaca) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 10, 2, 12),
      child: Row(
        children: [
          Expanded(
            child: Text(teks,
                style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: _teksUtama)),
          ),
          if (belumDibaca > 0)
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFFDCDDFB),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text('$belumDibaca Belum Dibaca',
                  style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: _biru)),
            ),
        ],
      ),
    );
  }

  Widget _chip(String teks, {required bool baru}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: baru ? const Color(0xFFDCDDFB) : const Color(0xFFE9E9FA),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
            color: baru ? _garisBaru : const Color(0xFFD5D6F2)),
      ),
      child: Text(teks,
          style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: baru ? _biru : const Color(0xFF2A2F6B))),
    );
  }

  Widget _kartu(NotifikasiItem n) {
    final baru = !n.dibaca;
    return GestureDetector(
      onTap: () => _bukaDetail(n),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: baru ? _kartuBaru : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: baru ? _garisBaru : _garis),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: baru ? _biru : const Color(0xFFEFEDFB),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(n.ikon,
                  size: 26, color: baru ? Colors.white : _teksUtama),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(n.judul,
                            style: const TextStyle(
                                fontSize: 16.5,
                                fontWeight: FontWeight.w700,
                                color: _teksUtama,
                                height: 1.3)),
                      ),
                      if (baru)
                        const Padding(
                          padding: EdgeInsets.only(left: 8, top: 6),
                          child: Icon(Icons.circle, size: 12, color: _biru),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(n.isi,
                      style: const TextStyle(
                          fontSize: 15, color: _teksKedua, height: 1.45)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Text(n.waktu,
                            style: const TextStyle(
                                fontSize: 13.5, color: _teksKedua)),
                      ),
                      _chip(n.kategori, baru: baru),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _kosong() {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.notifications_off_outlined,
              size: 56, color: Color(0xFFB0B3D6)),
          SizedBox(height: 10),
          Text('Belum ada notifikasi',
              style: TextStyle(fontSize: 14, color: _teksKedua)),
        ],
      ),
    );
  }
}