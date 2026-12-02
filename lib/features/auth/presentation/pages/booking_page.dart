import 'package:flutter/material.dart';
import 'payment_success_page.dart';

// ============================================================
//  WARNA (samakan dengan AppTheme kamu bila perlu)
// ============================================================
class _C {
  static const blue = Color(0xFF1B1FD8);
  static const navy = Color(0xFF0F1B4D);
  static const bg = Color(0xFFF1F1FA);
  static const lavender = Color(0xFFE4E5FB);
  static const lavenderSoft = Color(0xFFF0F0FF);
  static const field = Color(0xFFF1F1F7);
  static const line = Color(0xFFE3E6F2);
  static const muted = Color(0xFF6B7194);
  static const faint = Color(0xFFB4B8CC);
  static const red = Color(0xFFC62828);
  static const redSoft = Color(0xFFFDE8E8);
  static const green = Color(0xFF1E8E3E);
  static const felt = Color(0xFF0E2A22);
}

const _shadow = [
  BoxShadow(color: Color(0x141B1FD8), blurRadius: 18, offset: Offset(0, 6)),
];

// ============================================================
//  DATA (dummy — nanti bisa diganti data API)
// ============================================================
enum _Kat { vip, reguler, snooker }

class _Meja {
  final String no, nama, label, desc;
  final _Kat kat;
  final int harga;
  final List<String> tags;
  final String? selesai; // jika tidak null → sedang digunakan
  const _Meja(this.no, this.nama, this.kat, this.label, this.harga, this.desc,
      this.tags,
      {this.selesai});
  bool get busy => selesai != null;
}

const _daftarMeja = [
  _Meja('01', 'Rasson Ox 9ft', _Kat.vip, 'VIP ROOM A', 85000,
      'Ruang privat ber-AC dengan sofa mewah & karaoke system',
      ['Cloth Simonis 860 Blue', 'Aramith Pro Balls', 'Private Restroom']),
  _Meja('02', 'Diamond Pro-Am 9ft', _Kat.reguler, 'REGULAR OPEN', 55000,
      'Area tengah aula utama, pencahayaan turnamen tanpa bayangan',
      ['LED Tournament Lamp', 'Master Chalk Included', '9 Feet Standard']),
  _Meja('03', 'Min Table 9ft', _Kat.reguler, 'REGULAR OPEN', 50000,
      'Sesi aktif berlangsung. Pilih jam setelah 20:30 WIB', [],
      selesai: '20:30'),
  _Meja('04', 'Star Snooker 12ft', _Kat.snooker, 'TOURNAMENT SNOOKER', 110000,
      'Standar resmi World Snooker Championship dengan heated slate',
      ['Strachan 6811 Cloth', 'Steel Block Cushions', 'Precision Laser Level']),
  _Meja('05', 'Aramith Royal 9ft', _Kat.vip, 'VIP ROOM B', 90000,
      'Ruang privat dengan Smart TV dan sofa kulit untuk grup kecil',
      ['Cloth Simonis 860', 'Smart TV 55"', 'Private AC']),
  _Meja('06', 'Predator Black 9ft', _Kat.vip, 'VIP ROOM C', 95000,
      'Suite premium dengan mini bar dan lampu gantung biru',
      ['Mini Bar', 'Blue Pendant Lamp', 'Soundproof']),
  _Meja('07', 'Brunswick Classic 9ft', _Kat.reguler, 'REGULAR OPEN', 55000,
      'Sisi barat aula, dekat area santai pengunjung', [],
      selesai: '21:15'),
  _Meja('08', 'Rasson Arena 9ft', _Kat.reguler, 'REGULAR OPEN', 52000,
      'Dekat bar barista, cocok untuk main santai bersama teman',
      ['Simonis 760 Cloth', 'Chalk Included', '9 Feet Standard']),
  _Meja('09', 'Predator Arena 9ft', _Kat.reguler, 'REGULAR OPEN', 55000,
      'Sisi timur aula dengan sofa pengunjung dan scoreboard',
      ['LED Scoreboard', 'Master Chalk Included', '9 Feet Standard']),
  _Meja('10', 'Diamond Club 9ft', _Kat.reguler, 'REGULAR OPEN', 58000,
      'Sesi aktif berlangsung. Pilih jam setelah 22:00 WIB', [],
      selesai: '22:00'),
  _Meja('11', 'Rasson Classic 9ft', _Kat.reguler, 'REGULAR OPEN', 50000,
      'Sesi aktif berlangsung. Pilih jam setelah 20:45 WIB', [],
      selesai: '20:45'),
  _Meja('12', 'Star Snooker 12ft II', _Kat.snooker, 'TOURNAMENT SNOOKER',
      105000, 'Meja snooker kedua dengan pencahayaan khusus turnamen',
      ['Strachan 6811 Cloth', 'Extension Cues', 'Precision Laser Level']),
];

// jam yang sudah penuh (mock) untuk hari ini
const _penuhHariIni = {
  '01': {18},
  '02': {19, 20},
  '04': {17},
};

class _Dur {
  final int jam, pct;
  final String label, tag;
  final int style; // 0 biasa, 1 badge, 2 merah, 3 biru
  const _Dur(this.jam, this.label, this.tag, this.pct, this.style);
}

const _durasiOpsi = [
  _Dur(1, '1 Jam', 'Reguler', 0, 0),
  _Dur(2, '2 Jam', 'Hemat 10%', 10, 1),
  _Dur(3, '3 Jam', 'Free 1 Minuman', 0, 2),
  _Dur(4, 'Paket 4 Jam', 'Paket Malam', 15, 3),
];

const _jamMulai = [17, 18, 19, 20, 21, 22, 23, 24];
const _jamTutup = 26; // 02:00

const _cabang = [
  ('Billiardz Senayan, Lt. 3', '1.2 km'),
  ('Billiardz Kemang', '5.8 km'),
  ('Billiardz Kelapa Gading', '14 km'),
];

const _alamatCabang = [
  'Jl. Asia Afrika Kav. 8, Gelora, Jakarta Pusat',
  'Jl. Kemang Raya No. 21, Jakarta Selatan',
  'Boulevard Raya Blok A, Kelapa Gading, Jakarta Utara',
];
const _saldoBilliardzPay = 250000; // saldo contoh (mock)

const _hariPendek = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
const _hariPanjang = [
  'Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'
];
const _bulan = [
  'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', 'Juli', 'Agustus',
  'September', 'Oktober', 'November', 'Desember'
];

String _rp(int v) =>
    'Rp ${v.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]}.')}';
String _rb(int v) => 'Rp ${(v / 1000).round()}rb';
String _jam(int h) => '${(h % 24).toString().padLeft(2, '0')}:00';

enum _Slot { ok, lewat, penuh, tutup }

// ============================================================
//  HALAMAN BOOKING
// ============================================================
class BookingPage extends StatefulWidget {
  /// Nomor meja yang langsung terpilih, contoh: '04'
  final String? mejaAwal;
  const BookingPage({super.key, this.mejaAwal});
  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  late final DateTime _today;
  late final List<DateTime> _dates;

  int _cabangIdx = 0, _day = 0, _durIdx = 1;
  _Kat? _kategori; // null = semua
  String _no = '01';
  int? _mulai = 19;
  bool _stick = true, _tea = false;

  @override
  void initState() {
    super.initState();
    final n = DateTime.now();
    _today = DateTime(n.year, n.month, n.day);
    _dates = List.generate(7, (i) => _today.add(Duration(days: i)));
    if (widget.mejaAwal != null &&
        _daftarMeja.any((m) => m.no == widget.mejaAwal && !m.busy)) {
      _no = widget.mejaAwal!;
    }
    _validasiJam();
  }

  // ---------- turunan ----------
  _Meja get _meja => _daftarMeja.firstWhere((m) => m.no == _no,
      orElse: () => _daftarMeja.first);
  _Dur get _dur => _durasiOpsi[_durIdx];
  int get _base => _meja.harga * _dur.jam;
  int get _addons => (_stick ? 15000 : 0) + (_tea ? 20000 : 0);
  int get _diskon => (_base * _dur.pct / 100).round();
  int get _normal => _base + _addons;
  int get _total => _normal - _diskon;

  List<_Meja> get _tampil => _daftarMeja
      .where((m) => _kategori == null || m.kat == _kategori)
      .toList();

  int _hitung(_Kat? k) =>
      k == null ? _daftarMeja.length : _daftarMeja.where((m) => m.kat == k).length;

  _Slot _stateSlot(int h) {
    if (_day == 0 && h < 24 && h <= DateTime.now().hour) return _Slot.lewat;
    if (_day == 0 && (_penuhHariIni[_no] ?? const {}).contains(h)) {
      return _Slot.penuh;
    }
    if (h + _dur.jam > _jamTutup) return _Slot.tutup;
    return _Slot.ok;
  }

  void _validasiJam() {
    if (_mulai != null && _stateSlot(_mulai!) == _Slot.ok) return;
    _mulai = null;
    for (final h in _jamMulai) {
      if (_stateSlot(h) == _Slot.ok) {
        _mulai = h;
        break;
      }
    }
  }

  void _snack(String t) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
          content: Text(t),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2)));
  }

  String _tagHari(int i, DateTime d) {
    if (i == 0) return 'HARI INI';
    if (i == 1) return 'BESOK';
    if (d.weekday == DateTime.friday || d.weekday == DateTime.saturday) {
      return 'WEEKEND';
    }
    return _hariPanjang[d.weekday - 1].toUpperCase();
  }

  // ---------- aksi ----------
  void _pilihMeja(_Meja m) {
    if (m.busy) {
      _snack('Meja ${m.no} sedang digunakan, selesai ${m.selesai} WIB');
      return;
    }
    setState(() {
      _no = m.no;
      _validasiJam();
    });
  }

  void _gantiCabang() {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (_) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Align(
                alignment: Alignment.centerLeft,
                child: Text('Pilih cabang',
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: _C.navy))),
          ),
          for (var i = 0; i < _cabang.length; i++)
            ListTile(
              leading: Icon(Icons.storefront_outlined,
                  color: i == _cabangIdx ? _C.blue : _C.muted),
              title: Text(_cabang[i].$1,
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text('${_cabang[i].$2} dari lokasimu'),
              trailing: i == _cabangIdx
                  ? const Icon(Icons.check_circle, color: _C.blue)
                  : null,
              onTap: () {
                setState(() => _cabangIdx = i);
                Navigator.pop(context);
              },
            ),
          const SizedBox(height: 8),
        ]),
      ),
    );
  }

  void _lanjutBayar() {
    if (_mulai == null) {
      _snack('Belum ada jam yang tersedia untuk durasi ini');
      return;
    }
    final d = _dates[_day];
    final akhir = _mulai! + _dur.jam;
    final extra = [if (_stick) 'Sewa Cue Stick Custom Carbon', if (_tea) 'Paket Lemon Tea & Snack'];
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Align(
                alignment: Alignment.centerLeft,
                child: Text('Ringkasan booking',
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: _C.navy))),
            const SizedBox(height: 14),
            _row('Cabang', _cabang[_cabangIdx].$1),
            _row('Meja', 'Meja ${_meja.no} • ${_meja.nama}'),
            _row('Tanggal',
                '${_hariPanjang[d.weekday - 1]}, ${d.day} ${_bulan[d.month - 1]} ${d.year}'),
            _row('Waktu', '${_jam(_mulai!)} - ${_jam(akhir)} WIB (${_dur.jam} jam)'),
            _row('Tambahan', extra.isEmpty ? '-' : extra.join(', ')),
            const Divider(height: 24),
            _row('Harga meja', _rp(_base)),
            if (_addons > 0) _row('Pelengkap', _rp(_addons)),
            if (_diskon > 0) _row('Diskon', '-${_rp(_diskon)}', warna: _C.green),
            const SizedBox(height: 6),
            Row(children: [
              const Text('Total',
                  style: TextStyle(
                      fontWeight: FontWeight.w700, color: _C.navy)),
              const Spacer(),
              Text(_rp(_total),
                  style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: _C.navy)),
            ]),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton(
                style: FilledButton.styleFrom(
                    backgroundColor: _C.blue,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14))),
                onPressed: () {
                  Navigator.pop(ctx);
                  _bayar();
                },
                child: const Text('Bayar sekarang',
                    style: TextStyle(fontWeight: FontWeight.w800)),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  void _bayar() {
    if (_mulai == null) return;
    if (_total > _saldoBilliardzPay) {
      _snack('Saldo Billiardz Pay (${_rp(_saldoBilliardzPay)}) tidak cukup. Top up dulu.');
      return;
    }
    final now = DateTime.now();
    final d = _dates[_day];
    final akhir = _mulai! + _dur.jam;
    final ymd =
        '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}';
    final ms = now.millisecondsSinceEpoch.toString();
    final awalan = _day == 0
        ? 'Hari ini'
        : (_day == 1 ? 'Besok' : _hariPanjang[d.weekday - 1]);
    final chip = switch (_meja.kat) {
      _Kat.vip => 'VIP LOUNGE',
      _Kat.snooker => 'SNOOKER',
      _Kat.reguler => 'REGULAR',
    };
    final data = PaymentSuccessData(
      noStruk: '#BLZ-TRX-$ymd-${ms.substring(ms.length - 4)}',
      ref: ms.substring(ms.length - 10),
      mejaNo: _meja.no,
      mejaNama: _meja.nama,
      mejaDesc: _meja.tags.isNotEmpty ? _meja.tags.first : _meja.label,
      chipKategori: chip,
      cabang: _cabang[_cabangIdx].$1,
      alamat: _alamatCabang[_cabangIdx],
      tanggal: '$awalan, ${d.day} ${_bulan[d.month - 1].substring(0, 3)} ${d.year}',
      waktu: '${_jam(_mulai!)} - ${_jam(akhir)} WIB (${_dur.jam} Jam Sesi)',
      tambahan: [
        if (_stick)
          const PaymentAddon('Sewa Cue Stick Custom Carbon',
              'Predator Revo shaft', 15000),
        if (_tea)
          const PaymentAddon('Paket Free-Flow Lemon Tea & Snack',
              'Untuk 4 orang pemain', 20000),
      ],
      metode: 'Billiardz Pay',
      total: _total,
      sisaSaldo: _saldoBilliardzPay - _total,
      waktuBayar: now,
    );
    Navigator.push(context,
        MaterialPageRoute(builder: (_) => PaymentSuccessPage(data: data)));
  }

  Widget _row(String k, String v, {Color warna = _C.navy}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(
              width: 92,
              child: Text(k,
                  style: const TextStyle(fontSize: 13, color: _C.muted))),
          Expanded(
              child: Text(v,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: warna))),
        ]),
      );

  // ============================================================
  //  BUILD
  // ============================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _C.bg,
      body: Column(children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
            children: [
              _topBar(),
              const SizedBox(height: 12),
              _outlet(),
              const SizedBox(height: 22),
              _tanggal(),
              const SizedBox(height: 22),
              _kategoriSection(),
              const SizedBox(height: 14),
              for (final m in _tampil) ...[
                _kartuMeja(m),
                const SizedBox(height: 14),
              ],
              const SizedBox(height: 6),
              _durasiWaktu(),
              const SizedBox(height: 16),
              _pelengkap(),
              const SizedBox(height: 16),
              _infoTahan(),
            ],
          ),
        ),
        _totalBar(),
      ]),
    );
  }

  // ---------- Top bar ----------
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
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text.rich(TextSpan(children: [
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
              const Icon(Icons.location_on, size: 12, color: _C.blue),
              const SizedBox(width: 3),
              Expanded(
                child: Text('Billiardz Arena - ${_cabang[_cabangIdx].$1.replaceFirst('Billiardz ', '')}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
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

  // ---------- Outlet ----------
  Widget _outlet() {
    final siap = _daftarMeja.where((m) => !m.busy).length;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
          color: _C.lavender.withOpacity(.65),
          borderRadius: BorderRadius.circular(18),
          boxShadow: _shadow),
      child: Row(children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
              color: Colors.white, borderRadius: BorderRadius.circular(12)),
          child: const Icon(Icons.storefront_outlined, color: _C.blue),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(_cabang[_cabangIdx].$1,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: _C.navy)),
            const SizedBox(height: 5),
            Row(children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                    color: _C.lavender,
                    borderRadius: BorderRadius.circular(10)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.circle, size: 6, color: _C.blue),
                  const SizedBox(width: 4),
                  Text(_cabang[_cabangIdx].$2,
                      style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: _C.blue)),
                ]),
              ),
            ]),
            const SizedBox(height: 5),
            Row(children: [
              const Icon(Icons.schedule, size: 13, color: _C.red),
              const SizedBox(width: 4),
              const Flexible(
                child: Text('Buka sampai 02:00 WIB',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 11, color: _C.muted)),
              ),
              const SizedBox(width: 10),
              Text('$siap Meja Siap',
                  style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: _C.red)),
            ]),
          ]),
        ),
        const SizedBox(width: 6),
        OutlinedButton(
          onPressed: _gantiCabang,
          style: OutlinedButton.styleFrom(
              foregroundColor: _C.blue,
              backgroundColor: Colors.white,
              side: const BorderSide(color: _C.line),
              padding: const EdgeInsets.symmetric(horizontal: 10),
              minimumSize: const Size(0, 34),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10))),
          child: const Row(mainAxisSize: MainAxisSize.min, children: [
            Text('Ganti', style: TextStyle(fontSize: 12)),
            SizedBox(width: 4),
            Icon(Icons.swap_horiz, size: 16),
          ]),
        ),
      ]),
    );
  }

  // ---------- Tanggal ----------
  Widget _judul(IconData ic, String t, {Widget? kanan}) => Row(children: [
        Icon(ic, size: 18, color: _C.blue),
        const SizedBox(width: 8),
        Text(t,
            style: const TextStyle(
                fontSize: 15, fontWeight: FontWeight.w800, color: _C.navy)),
        const Spacer(),
        if (kanan != null) kanan,
      ]);

  Widget _tanggal() {
    final d = _dates[_day];
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _judul(Icons.calendar_month_outlined, 'Pilih Tanggal Main',
          kanan: Text('${_bulan[d.month - 1]} ${d.year}',
              style: const TextStyle(fontSize: 12, color: _C.muted))),
      const SizedBox(height: 12),
      SizedBox(
        height: 92,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          itemCount: _dates.length,
          separatorBuilder: (_, __) => const SizedBox(width: 10),
          itemBuilder: (_, i) {
            final dt = _dates[i];
            final on = i == _day;
            return GestureDetector(
              onTap: () => setState(() {
                _day = i;
                _validasiJam();
              }),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                width: 66,
                decoration: BoxDecoration(
                  color: on ? _C.blue : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: on
                      ? const [
                          BoxShadow(
                              color: Color(0x401B1FD8),
                              blurRadius: 14,
                              offset: Offset(0, 6))
                        ]
                      : _shadow,
                ),
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Text(_tagHari(i, dt),
                      style: TextStyle(
                          fontSize: 9,
                          letterSpacing: .6,
                          fontWeight: FontWeight.w800,
                          color: on ? Colors.white70 : _C.muted)),
                  const SizedBox(height: 4),
                  Text('${dt.day}',
                      style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: on ? Colors.white : _C.navy)),
                  Text(_hariPendek[dt.weekday - 1],
                      style: TextStyle(
                          fontSize: 11,
                          color: on ? Colors.white70 : _C.muted)),
                ]),
              ),
            );
          },
        ),
      ),
    ]);
  }

  // ---------- Kategori ----------
  Widget _kategoriSection() {
    final opsi = <(String, _Kat?)>[
      ('Semua', null),
      ('VIP Room', _Kat.vip),
      ('Regular 9ft', _Kat.reguler),
      ('Snooker 12ft', _Kat.snooker),
    ];
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _judul(Icons.visibility_outlined, 'Kategori Meja',
          kanan: const Row(children: [
            _Dot(_C.blue),
            SizedBox(width: 4),
            Text('Tersedia', style: TextStyle(fontSize: 11, color: _C.muted)),
            SizedBox(width: 10),
            _Dot(_C.faint),
            SizedBox(width: 4),
            Text('Penuh', style: TextStyle(fontSize: 11, color: _C.muted)),
          ])),
      const SizedBox(height: 12),
      SizedBox(
        height: 44,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: opsi.length,
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (_, i) {
            final on = _kategori == opsi[i].$2;
            return GestureDetector(
              onTap: () => setState(() => _kategori = opsi[i].$2),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: on ? _C.blue : Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: on ? null : _shadow,
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Text(opsi[i].$1,
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: on ? Colors.white : _C.navy)),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                        color: on ? Colors.white24 : _C.lavender,
                        borderRadius: BorderRadius.circular(10)),
                    child: Text('${_hitung(opsi[i].$2)}',
                        style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: on ? Colors.white : _C.blue)),
                  ),
                ]),
              ),
            );
          },
        ),
      ),
    ]);
  }

  // ---------- Kartu meja ----------
  Widget _kartuMeja(_Meja m) {
    final on = m.no == _no && !m.busy;
    final busy = m.busy;
    final snk = m.kat == _Kat.snooker;

    Widget label() => Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
          decoration: BoxDecoration(
              color: snk ? _C.redSoft : _C.lavender,
              borderRadius: BorderRadius.circular(8)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            if (m.kat == _Kat.vip) ...[
              const Icon(Icons.weekend_outlined, size: 12, color: _C.blue),
              const SizedBox(width: 4),
            ],
            if (snk) ...[
              const Icon(Icons.emoji_events_outlined, size: 12, color: _C.red),
              const SizedBox(width: 4),
            ],
            Text(m.label,
                style: TextStyle(
                    fontSize: 9.5,
                    letterSpacing: .5,
                    fontWeight: FontWeight.w800,
                    color: snk ? _C.red : _C.blue)),
          ]),
        );

    Widget status() => Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
          decoration: BoxDecoration(
              color: busy ? _C.redSoft : _C.lavender,
              borderRadius: BorderRadius.circular(10)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.circle, size: 6, color: busy ? _C.red : _C.blue),
            const SizedBox(width: 4),
            Text(busy ? 'Sedang Digunakan' : 'Tersedia',
                style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: busy ? _C.red : _C.blue)),
          ]),
        );

    final kartu = AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: on
            ? const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFDCDCF8), Color(0xFFF2F2FF)])
            : null,
        color: on ? null : (busy ? const Color(0xFFF4F4FA) : Colors.white),
        borderRadius: BorderRadius.circular(20),
        border: on ? Border.all(color: _C.blue.withOpacity(.35), width: 1.2) : null,
        boxShadow: busy ? null : _shadow,
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: Wrap(spacing: 8, runSpacing: 6, children: [label(), status()]),
          ),
          if (busy)
            Text('Selesai ${m.selesai}\nWIB',
                textAlign: TextAlign.right,
                style: const TextStyle(
                    fontSize: 10.5,
                    height: 1.3,
                    fontWeight: FontWeight.w700,
                    color: _C.red))
          else
            _Radio(on),
        ]),
        const SizedBox(height: 12),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: Text('Meja ${m.no} • ${m.nama}',
                style: TextStyle(
                    fontSize: 19,
                    height: 1.2,
                    fontWeight: FontWeight.w800,
                    color: busy ? _C.faint : _C.navy)),
          ),
          const SizedBox(width: 10),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(_rb(m.harga),
                style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: busy ? _C.faint : _C.navy)),
            Text('/ jam main',
                style: TextStyle(
                    fontSize: 10.5, color: busy ? _C.faint : _C.muted)),
          ]),
        ]),
        const SizedBox(height: 6),
        Text(m.desc,
            style: TextStyle(
                fontSize: 12.5,
                height: 1.35,
                color: busy ? _C.faint : _C.muted)),
        if (on) ...[
          const SizedBox(height: 12),
          const _MiniMeja(),
        ],
        if (m.tags.isNotEmpty) ...[
          const SizedBox(height: 12),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final t in m.tags)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                    color: on ? Colors.white.withOpacity(.7) : _C.field,
                    borderRadius: BorderRadius.circular(8)),
                child: Text(t,
                    style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: _C.navy)),
              ),
          ]),
        ],
      ]),
    );

    return GestureDetector(onTap: () => _pilihMeja(m), child: kartu);
  }

  // ---------- Durasi & waktu ----------
  Widget _durasiWaktu() {
    Widget sub(String t, {Widget? kanan}) => Row(children: [
          Text(t,
              style: const TextStyle(
                  fontSize: 10.5,
                  letterSpacing: .8,
                  fontWeight: FontWeight.w800,
                  color: _C.muted)),
          const Spacer(),
          if (kanan != null) kanan,
        ]);

    Widget durCell(int i) {
      final o = _durasiOpsi[i];
      final on = i == _durIdx;
      Widget tag;
      switch (o.style) {
        case 1:
          tag = Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            decoration: BoxDecoration(
                color: _C.blue, borderRadius: BorderRadius.circular(8)),
            child: Text(o.tag,
                style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: Colors.white)),
          );
        case 2:
          tag = Text(o.tag,
              style: const TextStyle(
                  fontSize: 10.5, fontWeight: FontWeight.w700, color: _C.red));
        case 3:
          tag = Text(o.tag,
              style: const TextStyle(
                  fontSize: 10.5, fontWeight: FontWeight.w700, color: _C.blue));
        default:
          tag = Text(o.tag,
              style: const TextStyle(fontSize: 10.5, color: _C.muted));
      }
      return Expanded(
        child: GestureDetector(
          onTap: () => setState(() {
            _durIdx = i;
            _validasiJam();
          }),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            height: 52,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: on ? _C.lavender : _C.field,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: on ? _C.blue.withOpacity(.4) : Colors.transparent),
            ),
            child: Row(children: [
              Flexible(
                child: Text(o.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: on ? _C.blue : _C.navy)),
              ),
              const Spacer(),
              Flexible(child: tag),
            ]),
          ),
        ),
      );
    }

    Widget slotCell(int h) {
      final st = _stateSlot(h);
      final on = _mulai == h && st == _Slot.ok;
      final enabled = st == _Slot.ok;
      final lbl = switch (st) {
        _Slot.lewat => 'LEWAT',
        _Slot.penuh => 'PENUH',
        _Slot.tutup => 'TUTUP',
        _Slot.ok => on ? 'DIPILIH' : 'TERSEDIA',
      };
      return Expanded(
        child: GestureDetector(
          onTap: enabled ? () => setState(() => _mulai = h) : null,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            height: 56,
            decoration: BoxDecoration(
              color: on ? _C.blue : (enabled ? _C.field : const Color(0xFFF7F7FB)),
              borderRadius: BorderRadius.circular(12),
              boxShadow: on
                  ? const [
                      BoxShadow(
                          color: Color(0x401B1FD8),
                          blurRadius: 10,
                          offset: Offset(0, 4))
                    ]
                  : null,
            ),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text(_jam(h),
                  style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: on
                          ? Colors.white
                          : (enabled ? _C.navy : _C.faint))),
              const SizedBox(height: 2),
              Text(lbl,
                  style: TextStyle(
                      fontSize: 8.5,
                      letterSpacing: .5,
                      fontWeight: FontWeight.w800,
                      color: on
                          ? Colors.white70
                          : (enabled ? _C.muted : _C.faint))),
            ]),
          ),
        ),
      );
    }

    Widget barisSlot(List<int> jam) => Row(children: [
          for (var i = 0; i < jam.length; i++) ...[
            slotCell(jam[i]),
            if (i != jam.length - 1) const SizedBox(width: 8),
          ]
        ]);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          boxShadow: _shadow),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Icon(Icons.update, size: 22, color: _C.blue),
          const SizedBox(width: 10),
          const Expanded(
            child: Text('Pilihan Durasi & Waktu Main',
                style: TextStyle(
                    fontSize: 16,
                    height: 1.25,
                    fontWeight: FontWeight.w800,
                    color: _C.navy)),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
                color: _C.lavender, borderRadius: BorderRadius.circular(12)),
            child: Text('Meja $_no\nTerpilih',
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 10,
                    height: 1.2,
                    fontWeight: FontWeight.w800,
                    color: _C.blue)),
          ),
        ]),
        const SizedBox(height: 18),
        sub('DURASI BERMAIN'),
        const SizedBox(height: 10),
        Row(children: [durCell(0), const SizedBox(width: 8), durCell(1)]),
        const SizedBox(height: 8),
        Row(children: [durCell(2), const SizedBox(width: 8), durCell(3)]),
        const SizedBox(height: 18),
        sub('MULAI JAM MAIN',
            kanan: const Text('Zona WIB (Jakarta)',
                style: TextStyle(fontSize: 11, color: _C.muted))),
        const SizedBox(height: 10),
        barisSlot(_jamMulai.sublist(0, 4)),
        const SizedBox(height: 8),
        barisSlot(_jamMulai.sublist(4)),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: _C.line)),
          child: Row(children: [
            const Icon(Icons.check_circle_outline, color: _C.blue),
            const SizedBox(width: 10),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Jadwal Sesi Terpilih:',
                    style: TextStyle(fontSize: 11, color: _C.muted)),
                const SizedBox(height: 2),
                Text(
                    _mulai == null
                        ? 'Belum ada jam tersedia'
                        : '${_jam(_mulai!)} - ${_jam(_mulai! + _dur.jam)} WIB (${_dur.jam} Jam Sesi)',
                    style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: _C.navy)),
              ]),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
              decoration: BoxDecoration(
                  color: _C.redSoft, borderRadius: BorderRadius.circular(8)),
              child: Text(_meja.label.replaceFirst('TOURNAMENT ', '').replaceFirst('REGULAR ', 'Regular ').replaceFirst('VIP ROOM', 'VIP Room'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: _C.red)),
            ),
          ]),
        ),
      ]),
    );
  }

  // ---------- Pelengkap ----------
  Widget _pelengkap() {
    Widget item(String judul, String desc, int harga, bool on, VoidCallback t) =>
        GestureDetector(
          onTap: t,
          child: Container(
            padding: const EdgeInsets.fromLTRB(6, 10, 12, 10),
            decoration: BoxDecoration(
                color: _C.field, borderRadius: BorderRadius.circular(14)),
            child: Row(children: [
              Checkbox(
                value: on,
                activeColor: _C.green,
                side: const BorderSide(color: _C.faint, width: 1.5),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(5)),
                onChanged: (_) => t(),
              ),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(judul,
                      style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: _C.navy)),
                  const SizedBox(height: 2),
                  Text(desc,
                      style: const TextStyle(
                          fontSize: 11.5, height: 1.3, color: _C.muted)),
                ]),
              ),
              const SizedBox(width: 8),
              Text('+${_rp(harga)}',
                  style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: _C.blue)),
            ]),
          ),
        );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: _C.lavender.withOpacity(.55),
          borderRadius: BorderRadius.circular(22),
          boxShadow: _shadow),
      child: Column(children: [
        Row(children: const [
          Icon(Icons.room_service_outlined, size: 22, color: _C.blue),
          SizedBox(width: 10),
          Expanded(
            child: Text('Pelengkap Sesi Permainan',
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: _C.navy)),
          ),
          Text('Opsional', style: TextStyle(fontSize: 11, color: _C.muted)),
        ]),
        const SizedBox(height: 12),
        item('Sewa Cue Stick Custom Carbon',
            'Predator Revo shaft, presisi tembakan maksimal', 15000, _stick,
            () => setState(() => _stick = !_stick)),
        const SizedBox(height: 10),
        item('Paket Free-Flow Lemon Tea & Snack',
            'Refill sepuasnya untuk 4 orang pemain', 20000, _tea,
            () => setState(() => _tea = !_tea)),
      ]),
    );
  }

  Widget _infoTahan() => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
            color: Colors.white.withOpacity(.7),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: _C.line)),
        child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(Icons.info_outline, size: 18, color: _C.red),
          SizedBox(width: 10),
          Expanded(
            child: Text.rich(TextSpan(
                style: TextStyle(fontSize: 12, height: 1.4, color: _C.muted),
                children: [
                  TextSpan(text: 'Meja otomatis ditahan selama '),
                  TextSpan(
                      text: '15 menit',
                      style: TextStyle(
                          fontWeight: FontWeight.w800, color: _C.navy)),
                  TextSpan(
                      text:
                          ' setelah waktu mulai. Pembatalan gratis s/d 1 jam sebelum sesi.'),
                ])),
          ),
        ]),
      );

  // ---------- Bar total ----------
  Widget _totalBar() {
    final extra = [if (_stick) 'Stick Carbon', if (_tea) 'Lemon Tea & Snack'];
    final ringkas =
        'Meja $_no (${_dur.jam} Jam)${extra.isEmpty ? '' : ' + ${extra.join(' + ')}'}';
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: _C.line)),
        boxShadow: [
          BoxShadow(color: Color(0x14000000), blurRadius: 14, offset: Offset(0, -4))
        ],
      ),
      child: Row(children: [
        Expanded(
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(children: [
                  const Text('Total Estimasi',
                      style: TextStyle(fontSize: 11, color: _C.muted)),
                  const SizedBox(width: 8),
                  if (_diskon > 0)
                    Container(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                          color: _C.lavender,
                          borderRadius: BorderRadius.circular(8)),
                      child: Text('Hemat ${_rb(_diskon)}',
                          style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: _C.blue)),
                    ),
                ]),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                    Text(_rp(_total),
                        style: const TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.w800,
                            color: _C.blue)),
                    if (_diskon > 0) ...[
                      const SizedBox(width: 8),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(_rp(_normal),
                            style: const TextStyle(
                                fontSize: 11,
                                color: _C.faint,
                                decoration: TextDecoration.lineThrough)),
                      ),
                    ],
                  ]),
                ),
                Text(ringkas,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11, color: _C.muted)),
              ]),
        ),
        const SizedBox(width: 12),
        FilledButton(
          onPressed: _lanjutBayar,
          style: FilledButton.styleFrom(
              backgroundColor: _C.blue,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 17),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16))),
          child: const Row(mainAxisSize: MainAxisSize.min, children: [
            Text('Lanjut Bayar',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
            SizedBox(width: 8),
            Icon(Icons.arrow_forward, size: 18),
          ]),
        ),
      ]),
    );
  }
}

// ============================================================
//  WIDGET KECIL
// ============================================================
class _Dot extends StatelessWidget {
  final Color c;
  const _Dot(this.c);
  @override
  Widget build(BuildContext context) => Container(
      width: 7,
      height: 7,
      decoration: BoxDecoration(color: c, shape: BoxShape.circle));
}

class _Radio extends StatelessWidget {
  final bool on;
  const _Radio(this.on);
  @override
  Widget build(BuildContext context) => AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: on ? _C.blue : Colors.transparent,
          border: Border.all(color: on ? _C.blue : _C.navy, width: 1.4),
        ),
        child: on ? const Icon(Icons.check, size: 15, color: Colors.white) : null,
      );
}

/// Ilustrasi meja billiard (dilihat dari atas) seperti di referensi
class _MiniMeja extends StatelessWidget {
  const _MiniMeja();

  Widget _pocket() => Container(
      width: 9,
      height: 9,
      decoration:
          const BoxDecoration(color: Colors.white, shape: BoxShape.circle));

  Widget _ball(Color c, String? n, {Color teks = Colors.white}) => Container(
        width: 15,
        height: 15,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: c, shape: BoxShape.circle),
        child: n == null
            ? null
            : Text(n,
                style: TextStyle(
                    fontSize: 8, fontWeight: FontWeight.w800, color: teks)),
      );

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
            color: Colors.white, borderRadius: BorderRadius.circular(12)),
        child: Container(
          height: 38,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
              color: _C.felt, borderRadius: BorderRadius.circular(8)),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            _pocket(),
            _pocket(),
            Row(mainAxisSize: MainAxisSize.min, children: [
              _ball(const Color(0xFFF2C200), '1', teks: Colors.black87),
              const SizedBox(width: 3),
              _ball(const Color(0xFFD62828), '3'),
              const SizedBox(width: 3),
              _ball(Colors.black, '8'),
              const SizedBox(width: 3),
              _ball(Colors.white, null),
            ]),
            _pocket(),
            _pocket(),
          ]),
        ),
      );
}