import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// ============================================================
//  WARNA
// ============================================================
class _C {
  static const blue = Color(0xFF1B1FD8);
  static const deep = Color(0xFF0B0BBF);
  static const ink = Color(0xFF14172B);
  static const bg = Color(0xFFF4F4FD);
  static const lavender = Color(0xFFE6E7FA);
  static const tonal = Color(0xFFE9E9F7);
  static const line = Color(0xFFE4E6F2);
  static const muted = Color(0xFF666B88);
  static const faint = Color(0xFFB4B8CC);
}

const _shadow = [
  BoxShadow(color: Color(0x0F1B1FD8), blurRadius: 16, offset: Offset(0, 5)),
];

// ============================================================
//  DATA YANG DIKIRIM DARI HALAMAN BOOKING
// ============================================================
class PaymentAddon {
  final String nama, desc;
  final int harga;
  const PaymentAddon(this.nama, this.desc, this.harga);
}

class PaymentSuccessData {
  final String noStruk, ref;
  final String mejaNo, mejaNama, mejaDesc, chipKategori;
  final String cabang, alamat;
  final String tanggal, waktu;
  final List<PaymentAddon> tambahan;
  final String metode;
  final int total, sisaSaldo;
  final DateTime waktuBayar;

  const PaymentSuccessData({
    required this.noStruk,
    required this.ref,
    required this.mejaNo,
    required this.mejaNama,
    required this.mejaDesc,
    required this.chipKategori,
    required this.cabang,
    required this.alamat,
    required this.tanggal,
    required this.waktu,
    required this.tambahan,
    required this.metode,
    required this.total,
    required this.sisaSaldo,
    required this.waktuBayar,
  });

  /// Data contoh (untuk mencoba halaman ini sendiri)
  factory PaymentSuccessData.contoh() => PaymentSuccessData(
        noStruk: '#BLZ-TRX-20241024-3841',
        ref: '9948210382',
        mejaNo: '01',
        mejaNama: 'VIP Room A',
        mejaDesc: 'Brunswick 9ft Tournament Cloth',
        chipKategori: 'VIP LOUNGE',
        cabang: 'Billiardz Senayan, Lt. 3',
        alamat: 'Jl. Asia Afrika Kav. 8, Gelora, Jakarta Pusat',
        tanggal: 'Hari ini, 24 Okt 2024',
        waktu: '19:00 - 21:00 WIB (2 Jam Sesi)',
        tambahan: const [
          PaymentAddon('Sewa Stick Carbon Premium',
              'Predator Air II Jump Cue', 25000)
        ],
        metode: 'Billiardz Pay',
        total: 153000,
        sisaSaldo: 97000,
        waktuBayar: DateTime.now(),
      );
}

const _bulanPendek = [
  'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov',
  'Des'
];

String _rp(int v) =>
    'Rp ${v.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]}.')}';

// ============================================================
//  HALAMAN PEMBAYARAN BERHASIL
// ============================================================
class PaymentSuccessPage extends StatelessWidget {
  final PaymentSuccessData? data;
  const PaymentSuccessPage({super.key, this.data});

  PaymentSuccessData get _d => data ?? PaymentSuccessData.contoh();

  void _snack(BuildContext c, String t) {
    ScaffoldMessenger.of(c)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
          content: Text(t),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2)));
  }

  void _keBeranda(BuildContext c) =>
      Navigator.of(c).popUntil((r) => r.isFirst);

  String _tanggalBayar() {
    final w = _d.waktuBayar;
    final hh = w.hour.toString().padLeft(2, '0');
    final mm = w.minute.toString().padLeft(2, '0');
    return '${w.day} ${_bulanPendek[w.month - 1]} ${w.year}, $hh:$mm WIB';
  }

  @override
  Widget build(BuildContext context) {
    final d = _d;
    return Scaffold(
      backgroundColor: _C.bg,
      body: SafeArea(
        child: Column(children: [
          // ---------- App bar ----------
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 6, 16, 0),
            child: Row(children: [
              IconButton(
                  onPressed: () => _keBeranda(context),
                  icon: const Icon(Icons.arrow_back, color: _C.ink)),
              const Text('Payment Success',
                  style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: _C.ink)),
              const Spacer(),
              const CircleAvatar(
                  radius: 17,
                  backgroundColor: _C.deep,
                  child: Icon(Icons.person, size: 19, color: Colors.white)),
            ]),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                _hero(),
                const SizedBox(height: 18),
                _total(d),
                const SizedBox(height: 16),
                _bukti(context, d),
                const SizedBox(height: 16),
                _rincian(d),
                const SizedBox(height: 20),
                SizedBox(
                  height: 54,
                  child: FilledButton(
                    onPressed: () => _keBeranda(context),
                    style: FilledButton.styleFrom(
                        backgroundColor: _C.tonal,
                        foregroundColor: _C.ink,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14))),
                    child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.home_outlined, size: 20),
                          SizedBox(width: 10),
                          Text('Kembali ke Beranda',
                              style: TextStyle(
                                  fontSize: 14.5, fontWeight: FontWeight.w800)),
                        ]),
                  ),
                ),
                const SizedBox(height: 16),
                GestureDetector(
                  onTap: () {
                    // TODO: buka WhatsApp CS dengan url_launcher
                    _snack(context, 'Menghubungi CS Arena…');
                  },
                  child: const Text.rich(
                    TextSpan(
                        style: TextStyle(fontSize: 12.5, color: _C.muted),
                        children: [
                          TextSpan(text: 'Kendala transaksi atau reservasi? '),
                          TextSpan(
                              text: 'Hubungi CS Arena',
                              style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: _C.blue)),
                        ]),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        ]),
      ),
    );
  }

  // ---------- Hero ----------
  Widget _hero() => Column(children: [
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 800),
          curve: Curves.elasticOut,
          builder: (_, v, child) =>
              Transform.scale(scale: v.clamp(0.0, 1.2), child: child),
          child: Container(
            width: 104,
            height: 104,
            decoration: const BoxDecoration(
                color: _C.lavender, shape: BoxShape.circle),
            alignment: Alignment.center,
            child: Container(
              width: 80,
              height: 80,
              decoration: const BoxDecoration(
                color: _C.deep,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                      color: Color(0x551B1FD8),
                      blurRadius: 18,
                      offset: Offset(0, 8))
                ],
              ),
              alignment: Alignment.center,
              child: Container(
                width: 34,
                height: 34,
                decoration: const BoxDecoration(
                    color: Colors.white, shape: BoxShape.circle),
                child: const Icon(Icons.check_rounded, color: _C.deep, size: 24),
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
              color: _C.lavender, borderRadius: BorderRadius.circular(20)),
          child: const Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.circle, size: 7, color: _C.blue),
            SizedBox(width: 6),
            Text('Lunas  •  Billiardz Pay',
                style: TextStyle(
                    fontSize: 11,
                    letterSpacing: .3,
                    fontWeight: FontWeight.w800,
                    color: _C.blue)),
          ]),
        ),
        const SizedBox(height: 14),
        const Text('Pembayaran Berhasil!',
            textAlign: TextAlign.center,
            style: TextStyle(
                fontSize: 26, fontWeight: FontWeight.w800, color: _C.ink)),
        const SizedBox(height: 8),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 12),
          child: Text(
              'Transaksi kamu telah dikonfirmasi. Meja disiapkan & lampu otomatis aktif tepat saat jam mulai.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, height: 1.45, color: _C.muted)),
        ),
      ]);

  // ---------- Total ----------
  Widget _total(PaymentSuccessData d) => Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: _shadow),
        child: Column(children: [
          const Text('TOTAL TAGIHAN',
              style: TextStyle(
                  fontSize: 10.5,
                  letterSpacing: 1.3,
                  fontWeight: FontWeight.w800,
                  color: _C.muted)),
          const SizedBox(height: 6),
          Text(_rp(d.total),
              style: const TextStyle(
                  fontSize: 34, fontWeight: FontWeight.w800, color: _C.ink)),
        ]),
      );

  // ---------- Bukti transaksi (struk) ----------
  Widget _bukti(BuildContext context, PaymentSuccessData d) {
    Widget takik(bool kiri) => Container(
          width: 12,
          height: 24,
          decoration: BoxDecoration(
            color: _C.bg,
            borderRadius: kiri
                ? const BorderRadius.horizontal(right: Radius.circular(12))
                : const BorderRadius.horizontal(left: Radius.circular(12)),
          ),
        );

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: _shadow),
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Bukti Transaksi Resmi',
                    style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: _C.ink)),
                const SizedBox(height: 3),
                Text(_tanggalBayar(),
                    style: const TextStyle(fontSize: 12, color: _C.muted)),
              ]),
            ),
            const Icon(Icons.check_circle_outline, color: _C.muted),
          ]),
        ),
        // garis sobekan
        Row(children: [
          takik(true),
          Expanded(
            child: LayoutBuilder(builder: (_, c) {
              final n = (c.maxWidth / 9).floor();
              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(
                    n,
                    (_) => Container(width: 4, height: 1.5, color: _C.line)),
              );
            }),
          ),
          takik(false),
        ]),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(children: [
            Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Nomor Struk Transaksi',
                      style: TextStyle(fontSize: 11.5, color: _C.muted)),
                  const SizedBox(height: 3),
                  Text(d.noStruk,
                      style: const TextStyle(
                          fontSize: 14,
                          letterSpacing: .3,
                          fontWeight: FontWeight.w800,
                          color: _C.blue)),
                ]),
              ),
              InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () {
                  Clipboard.setData(ClipboardData(text: d.noStruk));
                  _snack(context, 'Nomor struk disalin');
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                      color: _C.tonal, borderRadius: BorderRadius.circular(8)),
                  child: const Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.copy_rounded, size: 14, color: _C.ink),
                    SizedBox(width: 5),
                    Text('Salin',
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: _C.ink)),
                  ]),
                ),
              ),
            ]),
            const SizedBox(height: 12),
            GestureDetector(
              onTap: () {
                Clipboard.setData(ClipboardData(text: d.ref));
                _snack(context, 'Kode referensi disalin');
              },
              child: Row(children: [
                const Text('Kode Referensi IoT',
                    style: TextStyle(fontSize: 11.5, color: _C.muted)),
                const Spacer(),
                Text('REF: ${d.ref}',
                    style: const TextStyle(
                        fontSize: 12.5,
                        letterSpacing: .6,
                        fontFamily: 'monospace',
                        fontWeight: FontWeight.w700,
                        color: _C.ink)),
              ]),
            ),
          ]),
        ),
      ]),
    );
  }

  // ---------- Rincian meja ----------
  Widget _rincian(PaymentSuccessData d) {
    Widget item(IconData ikon, String label, Widget isi) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 11),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              width: 30,
              height: 30,
              decoration: const BoxDecoration(
                  color: _C.lavender, shape: BoxShape.circle),
              child: Icon(ikon, size: 15, color: _C.blue),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(label,
                    style: const TextStyle(
                        fontSize: 9.5,
                        letterSpacing: 1,
                        fontWeight: FontWeight.w800,
                        color: _C.muted)),
                const SizedBox(height: 4),
                isi,
              ]),
            ),
          ]),
        );

    Text tebal(String t) => Text(t,
        style: const TextStyle(
            fontSize: 14, fontWeight: FontWeight.w800, color: _C.ink));
    Text kecil(String t) => Text(t,
        style: const TextStyle(fontSize: 12, height: 1.4, color: _C.muted));

    const sekat = Divider(height: 1, color: _C.line);

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: _shadow),
      child: Column(children: [
        Row(children: [
          const Icon(Icons.table_bar_outlined, size: 20, color: _C.blue),
          const SizedBox(width: 8),
          const Text('Rincian Meja',
              style: TextStyle(
                  fontSize: 15, fontWeight: FontWeight.w800, color: _C.ink)),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            decoration: BoxDecoration(
                color: _C.lavender, borderRadius: BorderRadius.circular(8)),
            child: Text(d.chipKategori,
                style: const TextStyle(
                    fontSize: 9.5,
                    letterSpacing: .6,
                    fontWeight: FontWeight.w800,
                    color: _C.blue)),
          ),
        ]),
        const SizedBox(height: 6),
        item(Icons.sports_bar_outlined, 'MEJA & TIPE', Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              tebal('Meja ${d.mejaNo} • ${d.mejaNama}'),
              const SizedBox(height: 2),
              kecil(d.mejaDesc),
            ])),
        sekat,
        item(Icons.location_on_outlined, 'LOKASI ARENA', Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              tebal(d.cabang),
              const SizedBox(height: 2),
              kecil(d.alamat),
            ])),
        sekat,
        item(Icons.event_available_outlined, 'JADWAL MAIN', Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              tebal(d.tanggal),
              const SizedBox(height: 2),
              kecil(d.waktu),
            ])),
        sekat,
        item(Icons.add_circle_outline, 'PELENGKAP TAMBAHAN',
            d.tambahan.isEmpty
                ? kecil('Tidak ada pelengkap')
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (var i = 0; i < d.tambahan.length; i++) ...[
                        if (i > 0) const SizedBox(height: 8),
                        tebal('1x ${d.tambahan[i].nama}'),
                        const SizedBox(height: 2),
                        kecil('${d.tambahan[i].desc} (+ ${_rp(d.tambahan[i].harga)})'),
                      ]
                    ])),
        sekat,
        item(Icons.account_balance_wallet_outlined, 'METODE PEMBAYARAN',
            Row(children: [
              Expanded(child: tebal(d.metode)),
              Text('Sisa Saldo: ${_rp(d.sisaSaldo)}',
                  style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: _C.blue)),
            ])),
      ]),
    );
  }
}