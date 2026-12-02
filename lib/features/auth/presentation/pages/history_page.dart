import 'package:flutter/material.dart';
import 'booking_page.dart'; // untuk tombol "Booking Lagi"
import 'extension_page.dart'; // untuk tombol "Perpanjang"

// ============================================================
//  WARNA
// ============================================================
class _C {
  static const blue = Color(0xFF1B1FD8);
  static const navy = Color(0xFF0F1B4D);
  static const bg = Color(0xFFF5F4FD);
  static const lavender = Color(0xFFE6E7FA);
  static const tonal = Color(0xFFE9E9F7);
  static const line = Color(0xFFE6E8F3);
  static const muted = Color(0xFF6B7194);
  static const faint = Color(0xFFB4B8CC);
  static const green = Color(0xFF16A06B);
  static const greenSoft = Color(0xFFE5F6EE);
  static const red = Color(0xFFC62828);
  static const redSoft = Color(0xFFFDE8E8);
  static const star = Color(0xFFF5B400);
}

const _shadow = [
  BoxShadow(color: Color(0x101B1FD8), blurRadius: 16, offset: Offset(0, 5)),
];

// ============================================================
//  DATA (dummy — nanti ganti dengan data API reservasi)
// ============================================================
enum _St { aktif, selesai, batal }

class _Trx {
  final String kode, waktu, no, nama, lokasi, labelStruk;
  final int hariLalu, harga;
  final IconData? ikon;
  final _St st;
  final double? rating;
  final String? ulasan;
  const _Trx(this.kode, this.hariLalu, this.waktu, this.no, this.nama,
      this.lokasi, this.ikon, this.harga, this.st,
      {this.rating, this.ulasan, this.labelStruk = 'E-Receipt'});
}

const _semua = <_Trx>[
  // ---- Aktif ----
  _Trx('BLZ-A0001', 0, '19:00 - 21:00 WIB', '05', 'Aramith Royal 9ft',
      'VIP Room B • Billiardz Senayan', Icons.meeting_room_outlined, 180000,
      _St.aktif,
      ulasan: 'Tunjukkan QR ke kasir sebelum jam mulai',
      labelStruk: 'Lihat E-Ticket'),

  // ---- Selesai (14) ----
  _Trx('BLZ-S0101', 2, '20:00 - 22:00 WIB', '02', 'Brunswick Gold Crown',
      'Billiardz Arena Senayan • Regular Table', Icons.location_on_outlined,
      120000, _St.selesai,
      rating: 5.0, ulasan: 'Kain laken super licin, AC pas',
      labelStruk: 'Unduh E-Receipt'),
  _Trx('BLZ-S0102', 5, '19:00 - 21:00 WIB', '01', 'Rasson Ox VIP',
      'VIP Room A • Billiardz Senayan', Icons.meeting_room_outlined, 170000,
      _St.selesai,
      rating: 4.9, ulasan: 'Stick predator mantap'),
  _Trx('BLZ-S0103', 9, '15:00 - 18:00 WIB', '04', 'Star Tournament 12ft',
      'Snooker Hall 12ft • 3 Jam Sesi', Icons.sports_esports_outlined, 220000,
      _St.selesai,
      labelStruk: 'Lihat Invoice'),
  _Trx('BLZ-S0104', 12, '16:30 WIB', '02', 'Diamond Pro-Am',
      'Billiardz Arena Pondok Indah • 1 Jam', null, 82500, _St.selesai,
      labelStruk: 'Lihat Invoice'),
  _Trx('BLZ-S0105', 16, '18:00 - 20:00 WIB', '09', 'Predator Arena 9ft',
      'Billiardz Senayan • Regular Table', Icons.location_on_outlined, 110000,
      _St.selesai,
      rating: 4.8, ulasan: 'Lampu terang, scoreboard jelas'),
  _Trx('BLZ-S0106', 21, '20:00 - 23:00 WIB', '06', 'Predator Black 9ft',
      'VIP Room C • Billiardz Senayan', Icons.meeting_room_outlined, 285000,
      _St.selesai,
      rating: 5.0, ulasan: 'Mini bar lengkap, privat banget'),
  _Trx('BLZ-S0107', 27, '17:00 - 18:00 WIB', '08', 'Rasson Arena 9ft',
      'Billiardz Senayan • Regular Table', Icons.location_on_outlined, 52000,
      _St.selesai),
  _Trx('BLZ-S0108', 33, '19:30 - 21:30 WIB', '04', 'Star Tournament 12ft',
      'Snooker Hall 12ft • 2 Jam Sesi', Icons.sports_esports_outlined, 220000,
      _St.selesai,
      rating: 4.7, ulasan: 'Heated slate terasa bedanya'),
  _Trx('BLZ-S0109', 38, '21:00 - 23:00 WIB', '02', 'Diamond Pro-Am',
      'Billiardz Senayan • Regular Table', Icons.location_on_outlined, 110000,
      _St.selesai),
  _Trx('BLZ-S0110', 44, '16:00 - 19:00 WIB', '01', 'Rasson Ox VIP',
      'VIP Room A • Billiardz Senayan', Icons.meeting_room_outlined, 255000,
      _St.selesai,
      rating: 4.9),
  _Trx('BLZ-S0111', 51, '20:00 - 21:00 WIB', '12', 'Star Snooker 12ft II',
      'Snooker Hall 12ft • 1 Jam', Icons.sports_esports_outlined, 105000,
      _St.selesai),
  _Trx('BLZ-S0112', 58, '18:00 - 20:00 WIB', '09', 'Predator Arena 9ft',
      'Billiardz Kemang • Regular Table', Icons.location_on_outlined, 110000,
      _St.selesai,
      rating: 4.6, ulasan: 'Ramai tapi tetap nyaman'),
  _Trx('BLZ-S0113', 66, '19:00 - 22:00 WIB', '05', 'Aramith Royal 9ft',
      'VIP Room B • Billiardz Senayan', Icons.meeting_room_outlined, 270000,
      _St.selesai,
      rating: 5.0),
  _Trx('BLZ-S0114', 74, '15:00 - 16:00 WIB', '08', 'Rasson Arena 9ft',
      'Billiardz Senayan • Regular Table', Icons.location_on_outlined, 52000,
      _St.selesai),

  // ---- Dibatalkan (2) ----
  _Trx('BLZ-B0201', 3, '18:00 - 20:00 WIB', '06', 'Predator Black 9ft',
      'VIP Room C • Dibatalkan oleh pengguna', Icons.meeting_room_outlined,
      190000, _St.batal,
      labelStruk: 'Lihat Invoice'),
  _Trx('BLZ-B0202', 20, '20:00 - 21:00 WIB', '08', 'Rasson Arena 9ft',
      'Regular Table • Pembayaran kedaluwarsa', Icons.location_on_outlined,
      52000, _St.batal,
      labelStruk: 'Lihat Invoice'),
];

const _bulanPendek = [
  'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov',
  'Des'
];

String _rp(int v) =>
    'Rp ${v.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]}.')}';

// ============================================================
//  HALAMAN RIWAYAT
// ============================================================
class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});
  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  late final DateTime _today;
  _St _tab = _St.selesai;
  bool _bulanIni = false, _terbaru = true, _cari = false;
  String _q = '';
  final _qC = TextEditingController();

  @override
  void initState() {
    super.initState();
    final n = DateTime.now();
    _today = DateTime(n.year, n.month, n.day);
  }

  @override
  void dispose() {
    _qC.dispose();
    super.dispose();
  }

  DateTime _tgl(_Trx t) => _today.subtract(Duration(days: t.hariLalu));
  bool _diBulanIni(_Trx t) {
    final d = _tgl(t);
    return d.year == _today.year && d.month == _today.month;
  }

  String _fmt(_Trx t) {
    final d = _tgl(t);
    return '${d.day} ${_bulanPendek[d.month - 1]} ${d.year}';
  }

  int _hitungTab(_St s) => _semua.where((t) => t.st == s).length;

  List<_Trx> get _tabList => _semua.where((t) => t.st == _tab).toList();

  List<_Trx> get _tampil {
    final q = _q.toLowerCase();
    final l = _tabList.where((t) {
      final okB = !_bulanIni || _diBulanIni(t);
      final okQ = q.isEmpty ||
          t.nama.toLowerCase().contains(q) ||
          t.no.contains(q) ||
          t.lokasi.toLowerCase().contains(q) ||
          t.kode.toLowerCase().contains(q);
      return okB && okQ;
    }).toList();
    l.sort((a, b) =>
        _terbaru ? a.hariLalu.compareTo(b.hariLalu) : b.hariLalu.compareTo(a.hariLalu));
    return l;
  }

  void _snack(String t) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
          content: Text(t),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2)));
  }

  // ---------- aksi ----------
  void _unduhSemua() {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (ctx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Align(
                alignment: Alignment.centerLeft,
                child: Text('Unduh arsip E-Receipt',
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: _C.navy))),
          ),
          for (final o in const ['Bulan ini', '3 bulan terakhir', 'Semua transaksi'])
            ListTile(
              leading: const Icon(Icons.download_outlined, color: _C.blue),
              title: Text(o, style: const TextStyle(fontWeight: FontWeight.w700)),
              trailing: const Text('PDF',
                  style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: _C.muted)),
              onTap: () {
                Navigator.pop(ctx);
                _snack('Menyiapkan arsip: $o');
              },
            ),
          const SizedBox(height: 8),
        ]),
      ),
    );
  }

  void _struk(_Trx t) {
    final judul = t.st == _St.aktif ? 'E-Ticket' : 'E-Receipt';
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Row(children: [
              Text(judul,
                  style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: _C.navy)),
              const Spacer(),
              _StatusChip(t.st),
            ]),
            const SizedBox(height: 4),
            Align(
                alignment: Alignment.centerLeft,
                child: Text(t.kode,
                    style: const TextStyle(
                        fontSize: 12, letterSpacing: .6, color: _C.muted))),
            const SizedBox(height: 14),
            if (t.st == _St.aktif)
              Container(
                width: 120,
                height: 120,
                margin: const EdgeInsets.only(bottom: 14),
                decoration: BoxDecoration(
                    color: _C.tonal, borderRadius: BorderRadius.circular(14)),
                child: const Icon(Icons.qr_code_2, size: 96, color: _C.navy),
              ),
            _baris('Meja', 'Meja ${t.no} • ${t.nama}'),
            _baris('Lokasi', t.lokasi),
            _baris('Tanggal', _fmt(t)),
            _baris('Waktu', t.waktu),
            const Divider(height: 24),
            Row(children: [
              const Text('Total',
                  style: TextStyle(
                      fontWeight: FontWeight.w700, color: _C.navy)),
              const Spacer(),
              Text(_rp(t.harga),
                  style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: _C.navy)),
            ]),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                    backgroundColor: _C.blue,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12))),
                onPressed: () {
                  Navigator.pop(ctx);
                  _snack('$judul ${t.kode} diunduh (PDF)');
                },
                icon: const Icon(Icons.download_rounded, size: 18),
                label: const Text('Unduh PDF',
                    style: TextStyle(fontWeight: FontWeight.w800)),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _baris(String k, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(
              width: 72,
              child: Text(k,
                  style: const TextStyle(fontSize: 13, color: _C.muted))),
          Expanded(
              child: Text(v,
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: _C.navy))),
        ]),
      );

  void _bookingLagi(_Trx t) {
    Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => BookingPage(mejaAwal: t.no)));
  }

  void _perpanjang(_Trx t) {
    // Waktu sesi dibaca dari teks, contoh '19:00 - 21:00 WIB'
    final jam = RegExp(r'(\d{2}):\d{2}').allMatches(t.waktu).toList();
    final mulai = jam.isNotEmpty ? int.parse(jam.first.group(1)!) : 19;
    final akhir = jam.length > 1 ? int.parse(jam.last.group(1)!) : mulai + 2;
    Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => ExtensionPage(
                  kodeBooking: t.kode,
                  mejaNo: t.no,
                  mejaNama: t.nama,
                  lokasi: t.lokasi,
                  mulaiJam: mulai,
                  akhirJam: akhir,
                ))).then((ok) {
      if (ok == true) _snack('Sesi Meja ${t.no} berhasil diperpanjang');
    });
  }

  // ============================================================
  //  BUILD
  // ============================================================
  @override
  Widget build(BuildContext context) {
    final list = _tampil;
    final bulanIniCount = _tabList.where(_diBulanIni).length;
    return Scaffold(
      backgroundColor: _C.bg,
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: _topBar(),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
            children: [
              _judul(),
              if (_cari) ...[
                const SizedBox(height: 12),
                _searchField(),
              ],
              const SizedBox(height: 16),
              _tabs(),
              const SizedBox(height: 14),
              _filterRow(bulanIniCount),
              const SizedBox(height: 14),
              if (list.isEmpty)
                _kosong()
              else
                for (final t in list) ...[
                  _kartu(t),
                  const SizedBox(height: 14),
                ],
              const SizedBox(height: 6),
              _bantuan(),
            ],
          ),
        ),
      ]),
    );
  }

  Widget _topBar() => Row(children: [
        if (Navigator.of(context).canPop())
          IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back, color: _C.navy)),
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
              color: _C.navy, borderRadius: BorderRadius.circular(12)),
          child: const Icon(Icons.sports_bar_outlined,
              color: Colors.white, size: 21),
        ),
        const SizedBox(width: 10),
        const Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text.rich(TextSpan(children: [
              TextSpan(
                  text: 'BILLIARDZ',
                  style: TextStyle(
                      fontSize: 11,
                      letterSpacing: 1.3,
                      fontWeight: FontWeight.w800,
                      color: _C.blue)),
              TextSpan(
                  text: '  ·  Booking Meja',
                  style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: _C.navy)),
            ])),
            Row(children: [
              Icon(Icons.location_on, size: 12, color: _C.blue),
              SizedBox(width: 3),
              Expanded(
                child: Text('Billiardz Arena - Senayan',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: _C.blue)),
              ),
            ]),
          ]),
        ),
        IconButton(
            onPressed: () => _snack('Belum ada notifikasi baru'),
            icon: const Icon(Icons.notifications_none_rounded, color: _C.navy)),
        const CircleAvatar(
            radius: 18,
            backgroundColor: _C.blue,
            child: Icon(Icons.person, size: 20, color: Colors.white)),
      ]);

  Widget _judul() => Row(children: [
        const Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('ARSIP TRANSAKSI',
                style: TextStyle(
                    fontSize: 11,
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.w800,
                    color: _C.blue)),
            SizedBox(height: 2),
            Text('Riwayat & E-Receipt',
                style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: _C.navy)),
          ]),
        ),
        _bulat(Icons.search, () => setState(() {
              _cari = !_cari;
              if (!_cari) {
                _q = '';
                _qC.clear();
              }
            }), aktif: _cari),
        const SizedBox(width: 10),
        _bulat(Icons.file_download_outlined, _unduhSemua),
      ]);

  Widget _bulat(IconData i, VoidCallback t, {bool aktif = false}) => InkWell(
        customBorder: const CircleBorder(),
        onTap: t,
        child: Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
              color: aktif ? _C.blue : _C.lavender, shape: BoxShape.circle),
          child: Icon(i, size: 22, color: aktif ? Colors.white : _C.navy),
        ),
      );

  Widget _searchField() => TextField(
        controller: _qC,
        autofocus: true,
        onChanged: (v) => setState(() => _q = v.trim()),
        decoration: InputDecoration(
          hintText: 'Cari meja, lokasi, atau kode booking',
          hintStyle: const TextStyle(fontSize: 13, color: _C.muted),
          prefixIcon: const Icon(Icons.search, color: _C.muted),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(vertical: 13),
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: _C.line)),
          enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: _C.line)),
          focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: _C.blue, width: 1.5)),
        ),
      );

  // ---------- Tab Aktif / Selesai / Dibatalkan ----------
  Widget _tabs() {
    final opsi = [
      (_St.aktif, 'Aktif'),
      (_St.selesai, 'Selesai'),
      (_St.batal, 'Dibatalkan'),
    ];
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
          color: _C.lavender, borderRadius: BorderRadius.circular(16)),
      child: Row(children: [
        for (final o in opsi)
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _tab = o.$1),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                padding: const EdgeInsets.symmetric(vertical: 12),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: _tab == o.$1 ? _C.blue : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text('${o.$2} (${_hitungTab(o.$1)})',
                    style: TextStyle(
                        fontSize: 13,
                        letterSpacing: .4,
                        fontWeight: FontWeight.w800,
                        color: _tab == o.$1 ? Colors.white : _C.muted)),
              ),
            ),
          ),
      ]),
    );
  }

  Widget _filterRow(int bulanIniCount) {
    Widget chip(String t, bool on, VoidCallback tap) => GestureDetector(
          onTap: tap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
                color: on ? _C.blue : _C.lavender,
                borderRadius: BorderRadius.circular(20)),
            child: Text(t,
                style: TextStyle(
                    fontSize: 12,
                    letterSpacing: .4,
                    fontWeight: FontWeight.w800,
                    color: on ? Colors.white : _C.muted)),
          ),
        );
    return Row(children: [
      chip('Semua (${_tabList.length})', !_bulanIni,
          () => setState(() => _bulanIni = false)),
      const SizedBox(width: 8),
      chip('Bulan Ini ($bulanIniCount)', _bulanIni,
          () => setState(() => _bulanIni = true)),
      const Spacer(),
      GestureDetector(
        onTap: () => setState(() => _terbaru = !_terbaru),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Text('Diurutkan: ${_terbaru ? 'Terbaru' : 'Terlama'}',
              style: const TextStyle(
                  fontSize: 11,
                  letterSpacing: .4,
                  fontWeight: FontWeight.w700,
                  color: _C.muted)),
          const SizedBox(width: 2),
          Icon(_terbaru ? Icons.arrow_downward : Icons.arrow_upward,
              size: 12, color: _C.muted),
        ]),
      ),
    ]);
  }

  // ---------- Kartu transaksi ----------
  Widget _kartu(_Trx t) {
    final label = switch (t.st) {
      _St.batal => 'DIREFUND',
      _ => 'LUNAS',
    };
    final warnaLabel = t.st == _St.batal ? _C.red : _C.blue;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _C.line),
        boxShadow: _shadow,
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // tanggal + status
        Row(children: [
          ...[
            const Icon(Icons.calendar_today_outlined, size: 15, color: _C.muted),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Text('${_fmt(t)} • ${t.waktu}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    fontSize: 12,
                    letterSpacing: .3,
                    fontWeight: FontWeight.w600,
                    color: _C.muted)),
          ),
          _StatusChip(t.st),
        ]),
        const SizedBox(height: 12),
        // judul + harga
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: Text('Meja ${t.no} · ${t.nama}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: t.st == _St.batal ? _C.muted : _C.navy)),
          ),
          const SizedBox(width: 10),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(_rp(t.harga),
                style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: t.st == _St.batal ? _C.muted : _C.navy)),
            const SizedBox(height: 2),
            Text(label,
                style: TextStyle(
                    fontSize: 10.5,
                    letterSpacing: .8,
                    fontWeight: FontWeight.w800,
                    color: warnaLabel)),
          ]),
        ]),
        const SizedBox(height: 4),
        // lokasi
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (t.ikon != null) ...[
            Padding(
              padding: const EdgeInsets.only(top: 1),
              child: Icon(t.ikon, size: 16, color: _C.blue),
            ),
            const SizedBox(width: 7),
          ],
          Expanded(
            child: Text(t.lokasi,
                style: const TextStyle(
                    fontSize: 13, height: 1.3, color: _C.muted)),
          ),
        ]),
        // rating / catatan
        if (t.rating != null || (t.st == _St.aktif && t.ulasan != null)) ...[
          const SizedBox(height: 8),
          Row(children: [
            if (t.rating != null) ...[
              const Icon(Icons.star_border_rounded, size: 18, color: _C.star),
              const SizedBox(width: 5),
              Text(t.rating!.toStringAsFixed(1),
                  style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: _C.navy)),
              const SizedBox(width: 6),
            ] else ...[
              const Icon(Icons.qr_code_2, size: 16, color: _C.blue),
              const SizedBox(width: 6),
            ],
            if (t.ulasan != null)
              Expanded(
                child: Text(
                    t.rating != null ? '• "${t.ulasan}"' : t.ulasan!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 12, color: _C.muted)),
              ),
          ]),
        ],
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 12),
          child: Divider(height: 1, color: _C.line),
        ),
        // tombol
        Row(children: [
          Expanded(
            child: _Tombol(
              label: t.labelStruk,
              ikon: Icons.receipt_long_outlined,
              terisi: false,
              onTap: () => _struk(t),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: t.st == _St.aktif
                ? _Tombol(
                    label: 'Perpanjang',
                    ikon: Icons.more_time,
                    terisi: true,
                    onTap: () => _perpanjang(t))
                : _Tombol(
                    label: t.st == _St.batal ? 'Booking Ulang' : 'Booking Lagi',
                    ikon: Icons.refresh,
                    terisi: true,
                    onTap: () => _bookingLagi(t)),
          ),
        ]),
      ]),
    );
  }

  Widget _kosong() => Padding(
        padding: const EdgeInsets.symmetric(vertical: 48),
        child: Column(children: const [
          Icon(Icons.receipt_long_outlined, size: 48, color: _C.faint),
          SizedBox(height: 10),
          Text('Belum ada transaksi',
              style: TextStyle(
                  fontSize: 15, fontWeight: FontWeight.w800, color: _C.navy)),
          SizedBox(height: 2),
          Text('Coba ubah filter atau kata pencarian',
              style: TextStyle(fontSize: 12, color: _C.muted)),
        ]),
      );

  Widget _bantuan() => GestureDetector(
        onTap: () {
          // TODO: buka WhatsApp dengan url_launcher, contoh:
          // launchUrl(Uri.parse('https://wa.me/62812xxxxxxx'));
          _snack('Menghubungi Floor Manager via WhatsApp…');
        },
        child: const Padding(
          padding: EdgeInsets.symmetric(vertical: 8),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(Icons.headset_mic_outlined, size: 17, color: _C.blue),
            SizedBox(width: 8),
            Flexible(
              child: Text('Kendala Meja? Hubungi Floor Manager via WhatsApp',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12.5, color: _C.blue)),
            ),
          ]),
        ),
      );
}

// ============================================================
//  WIDGET KECIL
// ============================================================
class _StatusChip extends StatelessWidget {
  final _St st;
  const _StatusChip(this.st);
  @override
  Widget build(BuildContext context) {
    final (teks, fg, bg) = switch (st) {
      _St.selesai => ('Selesai', _C.green, _C.greenSoft),
      _St.aktif => ('Aktif', _C.blue, _C.lavender),
      _St.batal => ('Dibatalkan', _C.red, _C.redSoft),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration:
          BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.circle, size: 7, color: fg),
        const SizedBox(width: 5),
        Text(teks,
            style: TextStyle(
                fontSize: 11.5,
                letterSpacing: .3,
                fontWeight: FontWeight.w800,
                color: fg)),
      ]),
    );
  }
}

class _Tombol extends StatelessWidget {
  final String label;
  final IconData ikon;
  final bool terisi;
  final VoidCallback onTap;
  const _Tombol(
      {required this.label,
      required this.ikon,
      required this.terisi,
      required this.onTap});
  @override
  Widget build(BuildContext context) {
    final fg = terisi ? Colors.white : _C.navy;
    return Material(
      color: terisi ? _C.blue : _C.tonal,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 6),
          alignment: Alignment.center,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(ikon, size: 18, color: fg),
              const SizedBox(width: 8),
              Text(label,
                  style: TextStyle(
                      fontSize: 13.5,
                      letterSpacing: .3,
                      fontWeight: FontWeight.w800,
                      color: fg)),
            ]),
          ),
        ),
      ),
    );
  }
}