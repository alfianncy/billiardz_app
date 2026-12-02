import 'dart:async';
import 'dart:ui' show FontFeature;
import 'package:flutter/material.dart';

// ============================================================
//  WARNA
// ============================================================
class _C {
  static const blue = Color(0xFF1B1FD8);
  static const deep = Color(0xFF0B0BBF);
  static const ink = Color(0xFF14172B);
  static const bg = Color(0xFFF8F7FF);
  static const panel = Color(0xFFECECFB);
  static const lavender = Color(0xFFE2E3F8);
  static const tonal = Color(0xFFE9E9F7);
  static const line = Color(0xFFE4E6F2);
  static const muted = Color(0xFF666B88);
  static const faint = Color(0xFFA9ADC4);
  static const red = Color(0xFFC62828);
  static const redChip = Color(0xFFFFD9D6);
  static const redText = Color(0xFFB3261E);
}

const _shadow = [
  BoxShadow(color: Color(0x141B1FD8), blurRadius: 16, offset: Offset(0, 5)),
];

String _rp(int v) =>
    'Rp ${v.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]}.')}';

String _hhmm(int menit) {
  final m = menit % (24 * 60);
  return '${(m ~/ 60).toString().padLeft(2, '0')}:${(m % 60).toString().padLeft(2, '0')}';
}

// ============================================================
//  DATA PILIHAN
// ============================================================
class _Opsi {
  final String judul, ket;
  final String? badge, tag;
  final int menit;
  final int harga; // harga asli sebelum diskon
  final int diskon;
  final String labelDiskon;
  const _Opsi(this.judul, this.ket, this.menit, this.harga, this.diskon,
      {this.badge, this.tag, this.labelDiskon = 'Benefit Diskon Gold Member'});
  int get akhir => harga - diskon;
}

class _Lounge {
  final String judul, ket;
  final int harga;
  const _Lounge(this.judul, this.ket, this.harga);
}

const _lounge = [
  _Lounge('Pitcher Lemon Tea & Snack Platter',
      'Free refill es batu & kacang oven', 30000),
  _Lounge('Kaos Tangan Pro Cueist (3-Jari)',
      'Bahan breathable elastis microfiber', 10000),
];

class _Metode {
  final String nama, sub, tag;
  final IconData ikon;
  const _Metode(this.nama, this.sub, this.tag, this.ikon);
}

// ============================================================
//  HALAMAN PERPANJANGAN WAKTU
// ============================================================
class ExtensionPage extends StatefulWidget {
  final String kodeBooking, mejaNo, mejaNama, label, lokasi;
  final int tarifPerJam;
  final int sisaDetik; // sisa waktu sesi saat ini
  final int mulaiJam; // jam mulai sesi (0-23)
  final int akhirJam; // jam selesai sesi
  final int saldo;

  const ExtensionPage({
    super.key,
    this.kodeBooking = 'BK-2410-8829',
    this.mejaNo = '01',
    this.mejaNama = 'Rasson Ox 9ft',
    this.label = 'VIP ROOM A',
    this.lokasi = 'Billiardz Arena Senayan Lt. 3',
    this.tarifPerJam = 85000,
    this.sisaDetik = 14 * 60 + 24,
    this.mulaiJam = 19,
    this.akhirJam = 21,
    this.saldo = 250000,
  });

  @override
  State<ExtensionPage> createState() => _ExtensionPageState();
}

class _ExtensionPageState extends State<ExtensionPage> {
  late int _sisa;
  Timer? _timer;
  int _opsiIdx = 1;
  final Set<int> _loungePilih = {0};
  int _metodeIdx = 0;
  bool _proses = false;

  late final List<_Opsi> _opsi;
  late final int _totalSesiDetik;

  @override
  void initState() {
    super.initState();
    _sisa = widget.sisaDetik;
    _totalSesiDetik = (widget.akhirJam - widget.mulaiJam) * 3600;
    final t = widget.tarifPerJam;
    _opsi = [
      _Opsi('+30 Menit', 'Reguler', 30, t ~/ 2, 0),
      _Opsi('+1 Jam Penuh', 'Best Value', 60, t, (t * 0.1).round(),
          badge: 'PALING POPULER'),
      _Opsi('+2 Jam', 'Ekstra Santai', 120, t * 2, t * 2 - 145000,
          tag: 'MIDNIGHT', labelDiskon: 'Promo Midnight + Gold Member'),
    ];
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        if (_sisa > 0) _sisa--;
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  // ---------- turunan ----------
  _Opsi get _o => _opsi[_opsiIdx];
  int get _hargaLounge =>
      _loungePilih.fold(0, (a, i) => a + _lounge[i].harga);
  int get _totalAsli => _o.harga + _hargaLounge;
  int get _total => _totalAsli - _o.diskon;
  int get _akhirMenit => widget.akhirJam * 60 + _o.menit;
  String get _jamBaruSelesai => _hhmm(_akhirMenit);

  late final List<_Metode> _metode = [
    _Metode('Billiardz Pay', 'Saldo aktif: ${_rp(widget.saldo)}', '1-Tap',
        Icons.account_balance_wallet_outlined),
    const _Metode('QRIS', 'Scan dengan e-wallet atau m-banking', 'Instan',
        Icons.qr_code_2),
    const _Metode('Debit Card', 'Bayar dengan kartu debit terdaftar', 'Aman',
        Icons.credit_card_outlined),
  ];

  String get _hitungMundur {
    final h = (_sisa ~/ 3600).toString().padLeft(2, '0');
    final m = ((_sisa % 3600) ~/ 60).toString().padLeft(2, '0');
    final s = (_sisa % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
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
  void _gantiMetode() {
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
                child: Text('Pilih metode pembayaran',
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: _C.ink))),
          ),
          for (var i = 0; i < _metode.length; i++)
            ListTile(
              leading: CircleAvatar(
                  backgroundColor: _C.lavender,
                  child: Icon(_metode[i].ikon, color: _C.blue, size: 20)),
              title: Text(_metode[i].nama,
                  style: const TextStyle(fontWeight: FontWeight.w800)),
              subtitle: Text(_metode[i].sub),
              trailing: i == _metodeIdx
                  ? const Icon(Icons.check_circle, color: _C.blue)
                  : null,
              onTap: () {
                setState(() => _metodeIdx = i);
                Navigator.pop(ctx);
              },
            ),
          const SizedBox(height: 8),
        ]),
      ),
    );
  }

  Future<void> _bayar() async {
    if (_sisa <= 0) {
      _snack('Sesi sudah berakhir. Silakan booking ulang.');
      return;
    }
    if (_metodeIdx == 0 && _total > widget.saldo) {
      _snack('Saldo Billiardz Pay tidak cukup. Ganti metode atau top up.');
      return;
    }
    setState(() => _proses = true);
    await Future.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    setState(() => _proses = false);

    // TODO: kirim ke API perpanjangan, lalu buka halaman sukses kamu, contoh:
    // Navigator.pushReplacement(context, MaterialPageRoute(
    //   builder: (_) => ExtensionSuksesPage(...)));
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        icon: Container(
          width: 64,
          height: 64,
          decoration:
              const BoxDecoration(color: _C.deep, shape: BoxShape.circle),
          child: const Icon(Icons.check_rounded, color: Colors.white, size: 34),
        ),
        title: const Text('Perpanjangan berhasil!', textAlign: TextAlign.center),
        content: Text(
            'Sesi Meja ${widget.mejaNo} diperpanjang ${_o.menit >= 60 ? '${_o.menit ~/ 60} jam' : '${_o.menit} menit'} hingga $_jamBaruSelesai WIB.\nTotal dibayar ${_rp(_total)}.',
            textAlign: TextAlign.center),
        actions: [
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              style: FilledButton.styleFrom(backgroundColor: _C.deep),
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Selesai'),
            ),
          ),
        ],
      ),
    );
    if (mounted) Navigator.pop(context, true);
  }

  // ============================================================
  //  BUILD
  // ============================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _C.bg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.close, color: _C.ink)),
        titleSpacing: 0,
        title: const Text('Perpanjangan Waktu Berlangsung',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
                fontSize: 16.5, fontWeight: FontWeight.w800, color: _C.ink)),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: CircleAvatar(
                radius: 17,
                backgroundColor: _C.deep,
                child: Icon(Icons.person, size: 19, color: Colors.white)),
          ),
        ],
      ),
      body: Column(children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
            children: [
              _kartuSesi(),
              const SizedBox(height: 14),
              _banner(),
              const SizedBox(height: 22),
              _judulDurasi(),
              const SizedBox(height: 12),
              for (var i = 0; i < _opsi.length; i++) ...[
                _kartuOpsi(i),
                const SizedBox(height: 12),
              ],
              const SizedBox(height: 10),
              _judul('Lounge & Refill Tambahan'),
              const SizedBox(height: 12),
              for (var i = 0; i < _lounge.length; i++) ...[
                _kartuLounge(i),
                const SizedBox(height: 12),
              ],
              const SizedBox(height: 10),
              _judul('Metode Pembayaran Cepat'),
              const SizedBox(height: 12),
              _kartuMetode(),
              const SizedBox(height: 22),
              _rincian(),
              const SizedBox(height: 14),
              _info(),
              const SizedBox(height: 6),
              Center(
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Kembali ke Sesi Aktif',
                      style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: _C.ink)),
                ),
              ),
            ],
          ),
        ),
        _barBawah(),
      ]),
    );
  }

  Widget _judul(String t) => Text(t,
      style: const TextStyle(
          fontSize: 18, fontWeight: FontWeight.w800, color: _C.ink));

  Widget _judulDurasi() => Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Expanded(child: _judul('Pilih Tambahan Durasi')),
            const Icon(Icons.workspace_premium, size: 14, color: _C.deep),
            const SizedBox(width: 4),
            const Text('Gold Member -10%',
                style: TextStyle(
                    fontSize: 10.5,
                    letterSpacing: .3,
                    fontWeight: FontWeight.w800,
                    color: _C.deep)),
          ]);

  // ---------- Kartu sesi ----------
  Widget _kartuSesi() {
    final progres = _totalSesiDetik == 0
        ? 1.0
        : (1 - _sisa / _totalSesiDetik).clamp(0.0, 1.0);
    final menitSisa = _sisa ~/ 60;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: _shadow),
      child: Column(children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Wrap(spacing: 8, runSpacing: 6, children: [
                _chip(widget.label, _C.lavender, _C.deep),
                _chip(widget.kodeBooking, _C.tonal, _C.ink),
              ]),
              const SizedBox(height: 10),
              Text('Meja ${widget.mejaNo} • ${widget.mejaNama}',
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.w800, color: _C.ink)),
              const SizedBox(height: 4),
              Row(children: [
                const Icon(Icons.location_on, size: 13, color: _C.deep),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(widget.lokasi,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12, color: _C.muted)),
                ),
              ]),
            ]),
          ),
          const SizedBox(width: 10),
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
                color: _C.lavender, borderRadius: BorderRadius.circular(14)),
            child: const Icon(Icons.sports_bar_outlined, color: _C.deep, size: 26),
          ),
        ]),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
              color: _C.panel, borderRadius: BorderRadius.circular(14)),
          child: Column(children: [
            Row(children: [
              const Icon(Icons.circle, size: 10, color: _C.red),
              const SizedBox(width: 8),
              const Expanded(
                child: Text('SISA WAKTU BERMAIN',
                    style: TextStyle(
                        fontSize: 11,
                        letterSpacing: .6,
                        fontWeight: FontWeight.w800,
                        color: _C.red)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                    color: _C.redChip, borderRadius: BorderRadius.circular(12)),
                child: Text(
                    _sisa > 0 ? '$menitSisa Menit Tersisa' : 'Sesi Berakhir',
                    style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        color: _C.redText)),
              ),
            ]),
            const SizedBox(height: 10),
            Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text(_hitungMundur,
                  style: const TextStyle(
                      fontSize: 33,
                      fontWeight: FontWeight.w800,
                      fontFeatures: [FontFeature.tabularFigures()],
                      color: _C.ink)),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                    'Jadwal: ${_hhmm(widget.mulaiJam * 60)} - ${_hhmm(widget.akhirJam * 60)} WIB',
                    style: const TextStyle(fontSize: 11.5, color: _C.muted)),
              ),
            ]),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: progres,
                minHeight: 8,
                backgroundColor: _C.lavender,
                color: _C.deep,
              ),
            ),
          ]),
        ),
      ]),
    );
  }

  Widget _chip(String t, Color bg, Color fg) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration:
            BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
        child: Text(t,
            style: TextStyle(
                fontSize: 10,
                letterSpacing: .5,
                fontWeight: FontWeight.w800,
                color: fg)),
      );

  Widget _banner() => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: _shadow),
        child: Row(children: [
          Container(
            width: 38,
            height: 38,
            decoration: const BoxDecoration(
                color: _C.lavender, shape: BoxShape.circle),
            child: const Icon(Icons.verified_outlined, size: 20, color: _C.deep),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Meja Tersedia untuk Diperpanjang!',
                  style: TextStyle(
                      fontSize: 13,
                      height: 1.25,
                      fontWeight: FontWeight.w800,
                      color: _C.ink)),
              SizedBox(height: 2),
              Text('Tidak ada booking berikutnya s/d 23:00 WIB',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11.5, color: _C.muted)),
            ]),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
            decoration: BoxDecoration(
                color: _C.tonal, borderRadius: BorderRadius.circular(8)),
            child: const Text('Kondisi Prima',
                style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: _C.ink)),
          ),
        ]),
      );

  // ---------- Opsi durasi ----------
  Widget _penanda(bool on, {bool kotak = false}) => AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          color: on ? _C.deep : _C.lavender,
          shape: kotak ? BoxShape.rectangle : BoxShape.circle,
          borderRadius: kotak ? BorderRadius.circular(6) : null,
        ),
        child: on ? const Icon(Icons.check, size: 15, color: Colors.white) : null,
      );

  Widget _kartuOpsi(int i) {
    final o = _opsi[i];
    final on = i == _opsiIdx;
    return GestureDetector(
      onTap: () => setState(() => _opsiIdx = i),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: on
              ? const [
                  BoxShadow(
                      color: Color(0x261B1FD8),
                      blurRadius: 16,
                      offset: Offset(0, 6))
                ]
              : _shadow,
        ),
        child: Stack(children: [
          Padding(
            padding: EdgeInsets.fromLTRB(14, o.badge != null ? 26 : 16, 16, 16),
            child: Row(children: [
              _penanda(on),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Flexible(
                      child: Text(o.judul,
                          style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: _C.ink)),
                    ),
                    if (o.tag != null) ...[
                      const SizedBox(width: 8),
                      _chip(o.tag!, _C.lavender, _C.deep),
                    ],
                  ]),
                  const SizedBox(height: 3),
                  Text(
                      'Sesi hingga ${_hhmm(widget.akhirJam * 60 + o.menit)} WIB • ${o.ket}',
                      style: const TextStyle(
                          fontSize: 11.5, height: 1.3, color: _C.muted)),
                ]),
              ),
              const SizedBox(width: 8),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                if (o.diskon > 0)
                  Text(_rp(o.harga),
                      style: const TextStyle(
                          fontSize: 11.5,
                          color: _C.faint,
                          decoration: TextDecoration.lineThrough)),
                Text(_rp(o.akhir),
                    style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: o.diskon > 0 ? _C.deep : _C.ink)),
              ]),
            ]),
          ),
          if (o.badge != null)
            Positioned(
              right: 0,
              top: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: const BoxDecoration(
                  color: _C.deep,
                  borderRadius:
                      BorderRadius.only(bottomLeft: Radius.circular(12)),
                ),
                child: Text(o.badge!,
                    style: const TextStyle(
                        fontSize: 9.5,
                        letterSpacing: .6,
                        fontWeight: FontWeight.w800,
                        color: Colors.white)),
              ),
            ),
        ]),
      ),
    );
  }

  // ---------- Lounge ----------
  Widget _kartuLounge(int i) {
    final l = _lounge[i];
    final on = _loungePilih.contains(i);
    return GestureDetector(
      onTap: () => setState(() {
        on ? _loungePilih.remove(i) : _loungePilih.add(i);
      }),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: _shadow),
        child: Row(children: [
          _penanda(on, kotak: true),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(l.judul,
                  style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: _C.ink)),
              const SizedBox(height: 2),
              Text(l.ket,
                  style: const TextStyle(fontSize: 11.5, color: _C.muted)),
            ]),
          ),
          const SizedBox(width: 8),
          Text('+${_rp(l.harga)}',
              style: const TextStyle(
                  fontSize: 12.5, fontWeight: FontWeight.w800, color: _C.deep)),
        ]),
      ),
    );
  }

  // ---------- Metode ----------
  Widget _kartuMetode() {
    final m = _metode[_metodeIdx];
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: _shadow),
      child: Column(children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
              color: _C.panel, borderRadius: BorderRadius.circular(14)),
          child: Row(children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                  color: _C.deep, borderRadius: BorderRadius.circular(10)),
              child: Icon(m.ikon, color: Colors.white, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Flexible(
                    child: Text(m.nama,
                        style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: _C.ink)),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                        color: _C.lavender,
                        borderRadius: BorderRadius.circular(6)),
                    child: Text(m.tag,
                        style: const TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w800,
                            color: _C.muted)),
                  ),
                ]),
                const SizedBox(height: 2),
                Text(m.sub,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11.5, color: _C.muted)),
              ]),
            ),
            const Icon(Icons.radio_button_checked, color: _C.deep, size: 26),
          ]),
        ),
        InkWell(
          onTap: _gantiMetode,
          child: const Padding(
            padding: EdgeInsets.fromLTRB(4, 14, 4, 4),
            child: Row(children: [
              Icon(Icons.swap_horiz, size: 18, color: _C.muted),
              SizedBox(width: 8),
              Expanded(
                child: Text('Ganti ke QRIS / Debit Card',
                    style: TextStyle(fontSize: 12.5, color: _C.muted)),
              ),
              Icon(Icons.chevron_right, size: 20, color: _C.ink),
            ]),
          ),
        ),
      ]),
    );
  }

  // ---------- Rincian ----------
  Widget _rincian() {
    Widget baris(String k, String v, {Color? warna, Widget? ikon}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Row(children: [
            if (ikon != null) ...[ikon, const SizedBox(width: 6)],
            Expanded(
                child: Text(k,
                    style: TextStyle(
                        fontSize: 13.5, color: warna ?? _C.muted))),
            Text(v,
                style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: warna != null ? FontWeight.w700 : FontWeight.w500,
                    color: warna ?? _C.ink)),
          ]),
        );

    final durasiTeks = _o.menit >= 60 ? '+${_o.menit ~/ 60} Jam' : '+${_o.menit} Menit';
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: _shadow),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Expanded(
            child: Text('Rincian\nPerpanjangan',
                style: TextStyle(
                    fontSize: 18,
                    height: 1.25,
                    fontWeight: FontWeight.w800,
                    color: _C.ink)),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
            decoration: BoxDecoration(
                color: _C.panel, borderRadius: BorderRadius.circular(12)),
            child: Text(
                'Sesi Baru: ${_hhmm(widget.mulaiJam * 60)} -\n$_jamBaruSelesai',
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 10.5,
                    height: 1.3,
                    fontWeight: FontWeight.w700,
                    color: _C.muted)),
          ),
        ]),
        const SizedBox(height: 12),
        baris('Biaya Tambahan Meja ($durasiTeks)', _rp(_o.harga)),
        if (_hargaLounge > 0) baris('Lounge Refill & F&B', _rp(_hargaLounge)),
        if (_o.diskon > 0)
          baris(_o.labelDiskon, '-${_rp(_o.diskon)}',
              warna: _C.deep,
              ikon: const Icon(Icons.stars, size: 15, color: _C.deep)),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 10),
          child: Divider(height: 1, color: _C.line),
        ),
        Row(children: [
          const Text('Total Pembayaran',
              style: TextStyle(
                  fontSize: 14, fontWeight: FontWeight.w800, color: _C.ink)),
          const Spacer(),
          Text(_rp(_total),
              style: const TextStyle(
                  fontSize: 21, fontWeight: FontWeight.w800, color: _C.deep)),
        ]),
      ]),
    );
  }

  Widget _info() => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
            color: _C.panel, borderRadius: BorderRadius.circular(14)),
        child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(Icons.lightbulb_outline, size: 20, color: _C.ink),
          SizedBox(width: 12),
          Expanded(
            child: Text(
                'Lampu meja dan timer digital arena diperpanjang otomatis seketika setelah pembayaran terkonfirmasi tanpa jeda permainan.',
                style: TextStyle(fontSize: 12, height: 1.45, color: _C.muted)),
          ),
        ]),
      );

  // ---------- Bar bawah ----------
  Widget _barBawah() => Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: _C.line)),
          boxShadow: [
            BoxShadow(
                color: Color(0x14000000), blurRadius: 14, offset: Offset(0, -4))
          ],
        ),
        child: SafeArea(
          top: false,
          child: Row(children: [
            Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('TOTAL EKSTENSI',
                      style: TextStyle(
                          fontSize: 10,
                          letterSpacing: .8,
                          fontWeight: FontWeight.w800,
                          color: _C.muted)),
                  const SizedBox(height: 2),
                  Text(_rp(_total),
                      style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: _C.deep)),
                ]),
            const SizedBox(width: 16),
            Expanded(
              child: SizedBox(
                height: 54,
                child: FilledButton(
                  onPressed: _proses ? null : _bayar,
                  style: FilledButton.styleFrom(
                      backgroundColor: _C.deep,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14))),
                  child: _proses
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                              strokeWidth: 2.5, color: Colors.white))
                      : const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                              Text('Bayar & Perpanjang',
                                  style: TextStyle(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w800)),
                              SizedBox(width: 8),
                              Icon(Icons.arrow_forward, size: 18),
                            ]),
                ),
              ),
            ),
          ]),
        ),
      );
}