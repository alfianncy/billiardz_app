import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../application/services/payment_summary_service.dart';
import 'meja_foto.dart';

class PaymentSuccessPage extends StatefulWidget {
  final int reservasiId;

  // Data yang tidak ada di API (opsional)
  final String namaLokasi;
  final String alamatLokasi;
  final String? perlengkapan;
  final String? perlengkapanDetail;
  final int? sisaSaldo;
  final int? badgeCount;

  const PaymentSuccessPage({
    super.key,
    required this.reservasiId,
    this.namaLokasi = 'Billiardz Senayan, Lt. 3',
    this.alamatLokasi = 'Jl. Asia Afrika Kav. 19, Jakarta Pusat',
    this.perlengkapan,
    this.perlengkapanDetail,
    this.sisaSaldo,
    this.badgeCount,
  });

  @override
  State<PaymentSuccessPage> createState() => _PaymentSuccessPageState();
}

class _PaymentSuccessPageState extends State<PaymentSuccessPage> {
  static const Color _primary = Color(0xFF1D1BE8);
  static const Color _bg = Color(0xFFF8F8FD);
  static const Color _surface = Colors.white;
  static const Color _tonal = Color(0xFFF1F1FA);
  static const Color _tonalStrong = Color(0xFFE6E6F7);
  static const Color _textDark = Color(0xFF14142B);
  static const Color _textMuted = Color(0xFF6B6B80);
  static const Color _label = Color(0xFF8A8AA0);

  final _service = PaymentSummaryService();
  late Future<PaymentSummary> _future;

  @override
  void initState() {
    super.initState();
    _future = _service.getSummary(widget.reservasiId);
  }

  void _reload() {
    setState(() {
      _future = _service.getSummary(widget.reservasiId);
    });
  }

  static String _rupiah(int value) {
    final s = value.toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
      buf.write(s[i]);
    }
    return 'Rp $buf';
  }

  static const _bulan = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  static DateTime? _parseDate(String s) {
    if (s.length < 10) return null;
    return DateTime.tryParse(s.substring(0, 10));
  }

  static String _formatTanggal(String s) {
    final d = _parseDate(s);
    if (d == null) return s;
    return '${d.day} ${_bulan[d.month - 1]} ${d.year}';
  }

  static String _hariTanggal(String s) {
    final d = _parseDate(s);
    if (d == null) return s;
    final now = DateTime.now();
    final isToday =
        d.year == now.year && d.month == now.month && d.day == now.day;
    final text = _formatTanggal(s);
    return isToday ? 'Hari ini, $text' : text;
  }

  static String _jadwalJam(String jamMulai, int durasi) {
    final parts = jamMulai.split(':');
    final h = int.tryParse(parts.first);
    final m = parts.length > 1 ? parts[1].padLeft(2, '0') : '00';
    if (h == null) return jamMulai;
    final selesai = (h + durasi) % 24;
    final mulai = '${h.toString().padLeft(2, '0')}:$m';
    final akhir = '${selesai.toString().padLeft(2, '0')}:$m';
    return '$mulai - $akhir WIB (Durasi $durasi Jam)';
  }

  static String _nomorStruk(PaymentSummary s) {
    final d = _parseDate(s.tanggalBayar ?? s.tanggalMain) ?? DateTime.now();
    final tgl =
        '${d.year}${d.month.toString().padLeft(2, '0')}${d.day.toString().padLeft(2, '0')}';
    return '#BLZ-TRX-$tgl-${s.reservasiId.toString().padLeft(4, '0')}';
  }

  static String _kodeReferensi(PaymentSummary s) {
    final id = s.pembayaranId ?? s.reservasiId.toString();
    return '9948${id.padLeft(6, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Column(
          children: [
            _buildAppBar(context),
            Expanded(
              child: FutureBuilder<PaymentSummary>(
                future: _future,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const Center(
                      child: CircularProgressIndicator(color: _primary),
                    );
                  }
                  if (snapshot.hasError || snapshot.data == null) {
                    return _buildError('${snapshot.error}');
                  }
                  return _buildContent(context, snapshot.data!);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildError(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_rounded, size: 56, color: _textMuted),
            const SizedBox(height: 12),
            const Text(
              'Gagal memuat data pembayaran',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: _textDark,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, color: _textMuted),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _reload,
              style: ElevatedButton.styleFrom(
                backgroundColor: _primary,
                foregroundColor: Colors.white,
              ),
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Coba lagi'),
            ),
            TextButton(
              onPressed: () => _goHome(context),
              child: const Text('Kembali ke Beranda'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, PaymentSummary s) {
    final total = s.jumlahBayar ?? s.totalHarga;
    final metode = (s.metodeBayar == null || s.metodeBayar == 'null')
        ? '-'
        : s.metodeBayar!;
    final lunas =
        (s.statusBayar ?? '').toLowerCase() == 'lunas' ||
        s.statusReservasi.toLowerCase() == 'paid';

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      child: Column(
        children: [
          _buildSuccessHeader(total, metode, lunas),
          const SizedBox(height: 20),
          _buildReceiptCard(context, s),
          const SizedBox(height: 16),
          _buildDetailCard(s, metode),
          const SizedBox(height: 16),
          _buildHomeButton(context),
          const SizedBox(height: 16),
          _buildSupportLink(),
        ],
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return Container(
      color: _surface,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          IconButton(
            onPressed: () => _goHome(context),
            icon: const Icon(Icons.close_rounded, color: _textDark, size: 26),
          ),
          const SizedBox(width: 4),
          const Expanded(
            child: Text(
              'Payment Success',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: _textDark,
              ),
            ),
          ),
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: _primary,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.person_rounded,
              color: Colors.white,
              size: 22,
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
    );
  }

  Widget _buildSuccessHeader(int total, String metode, bool lunas) {
    return Column(
      children: [
        const SizedBox(height: 16),
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 92,
              height: 92,
              decoration: BoxDecoration(
                color: _primary,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: _primary.withOpacity(0.35),
                    blurRadius: 32,
                    spreadRadius: 4,
                  ),
                ],
              ),
              child: Center(
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
              ),
            ),
            if (widget.badgeCount != null)
              Positioned(
                top: -2,
                right: -6,
                child: Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.12),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '${widget.badgeCount}',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: _primary,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: _tonalStrong,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: _primary,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '${lunas ? 'Lunas' : 'Menunggu'} • $metode',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: _primary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        const Text(
          'Pembayaran Berhasil!',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.w900,
            color: _textDark,
            height: 1.15,
          ),
        ),
        const SizedBox(height: 10),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 24),
          child: Text(
            'Transaksi kamu telah dikonfirmasi. Meja disiapkan & lampu otomatis aktif tepat saat jam mulai.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: _textMuted, height: 1.45),
          ),
        ),
        const SizedBox(height: 20),
        Container(
          width: 230,
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: _tonal,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              const Text(
                'TOTAL TERBAYAR',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                  color: _label,
                ),
              ),
              const SizedBox(height: 4),
              FittedBox(
                child: Text(
                  _rupiah(total),
                  style: const TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.w900,
                    color: _textDark,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildReceiptCard(BuildContext context, PaymentSummary s) {
    final struk = _nomorStruk(s);
    final tanggal = _formatTanggal(s.tanggalBayar ?? s.tanggalMain);

    return Container(
      decoration: _cardDecoration(),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: _tonalStrong,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.receipt_long_rounded,
                    color: _primary,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Bukti Transaksi Resmi',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: _textDark,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        tanggal,
                        style: const TextStyle(fontSize: 12, color: _textMuted),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.verified_outlined,
                  color: _textMuted,
                  size: 24,
                ),
              ],
            ),
          ),
          SizedBox(
            height: 20,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 18),
                  child: SizedBox(
                    height: 1,
                    width: double.infinity,
                    child: CustomPaint(painter: _DashedLinePainter()),
                  ),
                ),
                Positioned(
                  left: -10,
                  child: Container(
                    width: 20,
                    height: 20,
                    decoration: const BoxDecoration(
                      color: _bg,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Positioned(
                  right: -10,
                  child: Container(
                    width: 20,
                    height: 20,
                    decoration: const BoxDecoration(
                      color: _bg,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Nomor Struk Transaksi',
                            style: TextStyle(fontSize: 13, color: _textMuted),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            struk,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: _textDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                    InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () {
                        Clipboard.setData(ClipboardData(text: struk));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Nomor struk disalin'),
                            duration: Duration(seconds: 2),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: _tonalStrong,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.copy_rounded, size: 15, color: _primary),
                            SizedBox(width: 6),
                            Text(
                              'Salin',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: _primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Kode Referensi IoT',
                      style: TextStyle(fontSize: 13, color: _textMuted),
                    ),
                    Text(
                      'REF: ${_kodeReferensi(s)}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: _textMuted,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailCard(PaymentSummary s, String metode) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.flag_rounded, color: _primary, size: 20),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Rincian Meja',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: _textDark,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: _tonalStrong,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  s.tipeMeja.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                    color: _primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          fotoMejaKartu(s.tipeMeja, width: double.infinity, height: 140),
          const SizedBox(height: 10),
          _detailTile(
            icon: Icons.table_restaurant_outlined,
            label: 'MEJA & TIPE',
            title: '${s.noMeja} • ${s.tipeMeja}',
            subtitle: 'ID Reservasi #${s.reservasiId}',
            filled: true,
          ),
          _detailTile(
            icon: Icons.location_on_outlined,
            label: 'LOKASI ARENA',
            title: widget.namaLokasi,
            subtitle: widget.alamatLokasi,
          ),
          _detailTile(
            icon: Icons.access_time_rounded,
            iconColor: _primary,
            label: 'JADWAL SESI MAIN',
            title: _hariTanggal(s.tanggalMain),
            titleColor: _primary,
            subtitle: _jadwalJam(s.jamMulai, s.durasiJam),
            subtitleColor: _textDark,
            subtitleBold: true,
            filled: true,
          ),
          if (widget.perlengkapan != null)
            _detailTile(
              icon: Icons.sports_gymnastics_rounded,
              label: 'PERLENGKAPAN TAMBAHAN',
              title: widget.perlengkapan!,
              subtitle: widget.perlengkapanDetail ?? '',
            ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _tonal,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const Padding(
                  padding: EdgeInsets.only(bottom: 4),
                  child: Icon(
                    Icons.account_balance_wallet_outlined,
                    color: _textMuted,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'METODE PEMBAYARAN',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                          color: _label,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        metode,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: _textDark,
                        ),
                      ),
                    ],
                  ),
                ),
                if (widget.sisaSaldo != null)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text(
                        'Sisa Saldo Dompet',
                        style: TextStyle(
                          fontSize: 11,
                          fontStyle: FontStyle.italic,
                          color: _label,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _rupiah(widget.sisaSaldo!),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          color: _primary,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailTile({
    required IconData icon,
    required String label,
    required String title,
    required String subtitle,
    Color iconColor = _textMuted,
    Color titleColor = _textDark,
    Color subtitleColor = _textMuted,
    bool subtitleBold = false,
    bool filled = false,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: filled ? _tonal : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                    color: _label,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: titleColor,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: subtitleBold
                        ? FontWeight.w700
                        : FontWeight.w400,
                    color: subtitleColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHomeButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton.icon(
        onPressed: () => _goHome(context),
        style: ElevatedButton.styleFrom(
          backgroundColor: _tonalStrong,
          foregroundColor: _textDark,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        icon: const Icon(Icons.home_outlined, size: 22),
        label: const Text(
          'Kembali ke Beranda',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
        ),
      ),
    );
  }

  Widget _buildSupportLink() {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'Kendala transaksi atau reservasi? ',
          style: TextStyle(fontSize: 12, color: _textMuted),
        ),
        Text(
          'Hubungi CS Arena',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: _primary,
          ),
        ),
        SizedBox(width: 3),
        Icon(Icons.north_east_rounded, size: 13, color: _primary),
      ],
    );
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: _surface,
      borderRadius: BorderRadius.circular(20),
      boxShadow: [
        BoxShadow(
          color: const Color(0xFF1D1BE8).withOpacity(0.06),
          blurRadius: 18,
          offset: const Offset(0, 6),
        ),
      ],
    );
  }

  void _goHome(BuildContext context) {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }
}

class _DashedLinePainter extends CustomPainter {
  const _DashedLinePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFD5D5E6)
      ..strokeWidth = 1.5;
    const dashWidth = 6.0;
    const dashSpace = 5.0;
    double x = 0;
    while (x < size.width) {
      canvas.drawLine(Offset(x, 0), Offset(x + dashWidth, 0), paint);
      x += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
