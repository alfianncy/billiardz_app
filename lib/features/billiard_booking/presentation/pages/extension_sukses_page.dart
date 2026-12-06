import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'payment_success_page.dart';

class ExtensionSuksesPage extends StatefulWidget {
  /// Reservasi yang diperpanjang (dipakai untuk mengambil data dari API).
  final int? reservasiId;

  /// Tambahan durasi dalam menit (30, 60, 120).
  final int? additionalMinutes;

  // Parameter lama, dipertahankan supaya pemanggilan lama tetap valid.
  final Object? updatedBooking;
  final int additionalHours;
  final Object? notifier;

  const ExtensionSuksesPage({
    super.key,
    this.reservasiId,
    this.additionalMinutes,
    this.updatedBooking,
    this.additionalHours = 1,
    this.notifier,
  });

  @override
  State<ExtensionSuksesPage> createState() => _ExtensionSuksesPageState();
}

class _ExtensionSuksesPageState extends State<ExtensionSuksesPage> {
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: 'https://apilearn.kaylabs.id/api/v1/p-10lb7nap',
      connectTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 20),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ),
  );

  static const Color _bg = Color(0xFFFBF8FF);
  static const Color _biru = Color(0xFF0000C8);
  static const Color _biruMuda = Color(0xFFE7EAFA);
  static const Color _teksUtama = Color(0xFF14142B);
  static const Color _teksKedua = Color(0xFF5D6475);
  static const Color _garis = Color(0xFFE9E7F5);
  static const Color _hijau = Color(0xFF0F9D6B);
  static const Color _hijauMuda = Color(0xFFE3F6EE);

  bool _loading = true;
  String? _error;

  String _noMeja = '-';
  String _tipeMeja = '-';
  DateTime? _mulai;
  DateTime? _selesai;
  int _total = 0;
  String _metode = '-';
  bool _lunas = false;
  String _noTransaksi = '-';
  int _tambahMenit = 60;

  Timer? _timer;
  DateTime _sekarang = DateTime.now();

  @override
  void initState() {
    super.initState();
    _tambahMenit = widget.additionalMinutes ?? (widget.additionalHours * 60);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _sekarang = DateTime.now());
    });
    _muat();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  // ------------------------------------------------------------
  // DATA
  // ------------------------------------------------------------
  List<Map<String, dynamic>> _daftar(dynamic data) {
    dynamic isi = data;
    if (isi is Map && isi['data'] is List) isi = isi['data'];
    if (isi is! List) return [];
    return isi
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  Future<List<Map<String, dynamic>>> _ambil(String endpoint) async {
    try {
      final r = await _dio.get(endpoint);
      return _daftar(r.data);
    } on DioException {
      return [];
    }
  }

  String _dua(int n) => n.toString().padLeft(2, '0');

  Future<void> _muat() async {
    final id = widget.reservasiId;
    if (id == null) {
      setState(() {
        _error = 'ID reservasi tidak diketahui.';
        _loading = false;
      });
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final hasil = await Future.wait([
        _dio.get('/reservasi').then((r) => _daftar(r.data)),
        _ambil('/meja'),
        _ambil('/perpanjangan'),
        _ambil('/pembayaran'),
      ]);

      Map<String, dynamic>? res;
      for (final r in hasil[0]) {
        if ('${r['id']}' == '$id') {
          res = r;
          break;
        }
      }
      if (res == null) throw Exception('Reservasi #$id tidak ditemukan');

      Map<String, dynamic>? meja;
      for (final m in hasil[1]) {
        if ('${m['id']}' == '${res['meja_id']}') {
          meja = m;
          break;
        }
      }

      final perp = hasil[2].where((p) => '${p['booking_id']}' == '$id').toList();
      final bayar =
          hasil[3].where((b) => '${b['reservasi_id']}' == '$id').toList();

      // Jadwal
      final t = '${res['tanggal_main']}';
      final tgl = DateTime.tryParse(t.length >= 10 ? t.substring(0, 10) : t);
      if (tgl == null) throw Exception('Tanggal reservasi tidak valid');
      final bag = '${res['jam_mulai']}'.split(':');
      final jam = int.tryParse(bag.first) ?? 0;
      final menit = bag.length > 1 ? (int.tryParse(bag[1]) ?? 0) : 0;
      final mulai = DateTime(tgl.year, tgl.month, tgl.day, jam, menit);

      DateTime selesai =
          mulai.add(Duration(hours: int.tryParse('${res['durasi_jam']}') ?? 1));

      int total = 0;
      String noTrx = '#TRX-EXT-${'$id'.padLeft(5, '0')}';
      if (perp.isNotEmpty) {
        final p = perp.last;
        final js = '${p['jam_selesai_baru']}'.split(':');
        final jh = int.tryParse(js.first);
        if (jh != null) {
          final jm = js.length > 1 ? (int.tryParse(js[1]) ?? 0) : 0;
          var akhir = DateTime(tgl.year, tgl.month, tgl.day, jh, jm);
          if (!akhir.isAfter(mulai)) akhir = akhir.add(const Duration(days: 1));
          selesai = akhir;
        }
        total = int.tryParse('${p['biaya_tambahan']}') ?? 0;
        noTrx = '#TRX-EXT-${'${p['id']}'.padLeft(5, '0')}';
      }

      String metode = '-';
      bool lunas = false;
      if (bayar.isNotEmpty) {
        final b = bayar.last;
        metode = _namaMetode('${b['metode_bayar']}');
        lunas = '${b['status_bayar']}'.toLowerCase().contains('lunas');
        if (total == 0) total = int.tryParse('${b['jumlah_bayar']}') ?? 0;
      }

      final no = '${meja?['no_meja'] ?? res['meja_id']}'.trim();

      if (!mounted) return;
      setState(() {
        _noMeja = no.toLowerCase().contains('meja') ? no : 'Meja $no';
        _tipeMeja = '${meja?['tipe_meja'] ?? '-'}';
        _mulai = mulai;
        _selesai = selesai;
        _total = total;
        _metode = metode;
        _lunas = lunas;
        _noTransaksi = noTrx;
        _loading = false;
      });
    } on DioException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.response?.statusCode == null
            ? 'Tidak bisa tersambung ke server.'
            : 'Server menjawab kode ${e.response?.statusCode}';
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = '$e'.replaceFirst('Exception: ', '');
        _loading = false;
      });
    }
  }

  String _namaMetode(String m) {
    final x = m.toLowerCase();
    if (x.contains('saldo')) return 'Billiardz Pay';
    if (x.contains('debit')) return 'Debit Card';
    if (x.contains('qris')) return 'QRIS';
    return m.isEmpty || m == 'null' ? '-' : m;
  }

  // ------------------------------------------------------------
  // FORMAT
  // ------------------------------------------------------------
  String _rupiah(int v) {
    final s = v.toString();
    final b = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
      b.write(s[i]);
    }
    return 'Rp $b';
  }

  String get _labelTambah {
    if (_tambahMenit >= 60 && _tambahMenit % 60 == 0) {
      return '+${_tambahMenit ~/ 60} Jam';
    }
    return '+$_tambahMenit Menit';
  }

  String get _totalJam {
    if (_mulai == null || _selesai == null) return '-';
    final menit = _selesai!.difference(_mulai!).inMinutes;
    if (menit % 60 == 0) return '${menit ~/ 60} Jam';
    return '${(menit / 60).toStringAsFixed(1).replaceAll('.', ',')} Jam';
  }

  String get _hitungMundur {
    if (_selesai == null) return '00:00:00';
    var d = _selesai!.difference(_sekarang);
    if (d.isNegative) d = Duration.zero;
    return '${_dua(d.inHours)}:${_dua(d.inMinutes.remainder(60))}:${_dua(d.inSeconds.remainder(60))}';
  }

  String get _jamSelesai =>
      _selesai == null ? '-' : '${_dua(_selesai!.hour)}:${_dua(_selesai!.minute)}';

  // ------------------------------------------------------------
  // AKSI
  // ------------------------------------------------------------
  void _keBeranda() {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  void _lihatReceipt() {
    final id = widget.reservasiId;
    if (id == null) return;
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => PaymentSuccessPage(reservasiId: id)),
    );
  }

  void _salinTransaksi() {
    Clipboard.setData(ClipboardData(text: _noTransaksi));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Nomor transaksi disalin'),
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 2),
      ),
    );
  }

  // ============================================================
  // TAMPILAN
  // ============================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Column(
          children: [
            _appBar(),
            Expanded(child: _isi()),
          ],
        ),
      ),
    );
  }

  Widget _appBar() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          IconButton(
            onPressed: _keBeranda,
            icon: const Icon(Icons.arrow_back_rounded,
                color: _teksUtama, size: 26),
          ),
          const Expanded(
            child: Text('Session Extension Success',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: _teksUtama)),
          ),
          GestureDetector(
            onTap: _keBeranda,
            child: Container(
              width: 38,
              height: 38,
              decoration:
                  const BoxDecoration(color: _biru, shape: BoxShape.circle),
              child: const Icon(Icons.person_rounded,
                  color: Colors.white, size: 20),
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
    );
  }

  Widget _isi() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator(color: _biru));
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off_rounded, size: 52, color: _teksKedua),
              const SizedBox(height: 10),
              const Text('Gagal memuat data perpanjangan',
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: _teksUtama)),
              const SizedBox(height: 6),
              Text(_error!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12, color: _teksKedua)),
              const SizedBox(height: 14),
              ElevatedButton(
                onPressed: _muat,
                style: ElevatedButton.styleFrom(
                    backgroundColor: _biru, foregroundColor: Colors.white),
                child: const Text('Coba lagi'),
              ),
              TextButton(
                  onPressed: _keBeranda,
                  child: const Text('Kembali ke Beranda')),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      color: _biru,
      onRefresh: _muat,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 28, 16, 24),
        children: [
          _ikonSukses(),
          const SizedBox(height: 18),
          Center(
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                color: _hijauMuda,
                borderRadius: BorderRadius.circular(999),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.circle, size: 8, color: _hijau),
                  SizedBox(width: 8),
                  Text('PERPANJANGAN AKTIF',
                      style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.6,
                          color: _hijau)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          const Text('Sesi Berhasil Diperpanjang!',
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.w900,
                  color: _teksUtama)),
          const SizedBox(height: 8),
          Text.rich(
            TextSpan(
              style: const TextStyle(
                  fontSize: 14, color: _teksKedua, height: 1.4),
              children: [
                TextSpan(text: 'Waktu bermain Anda di $_noMeja telah\nditambahkan '),
                TextSpan(
                    text: _labelTambah,
                    style: const TextStyle(
                        color: _biru, fontWeight: FontWeight.w800)),
                const TextSpan(text: '.'),
              ],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 22),
          _kartuTimer(),
          const SizedBox(height: 16),
          _kartuRincian(),
          const SizedBox(height: 22),
          SizedBox(
            height: 56,
            child: ElevatedButton.icon(
              onPressed: _keBeranda,
              style: ElevatedButton.styleFrom(
                backgroundColor: _biru,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
              icon: const Icon(Icons.sports_gymnastics_rounded, size: 20),
              label: Flexible(
                child: Text('Lanjut Main di $_noMeja',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w800)),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 50,
            child: OutlinedButton.icon(
              onPressed: _lihatReceipt,
              style: OutlinedButton.styleFrom(
                foregroundColor: _teksUtama,
                backgroundColor: Colors.white,
                side: const BorderSide(color: _garis),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              icon: const Icon(Icons.receipt_long_rounded,
                  size: 18, color: _biru),
              label: const Text('Lihat Bukti Transaksi (E-Receipt)',
                  style:
                      TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _ikonSukses() {
    return Center(
      child: Container(
        width: 108,
        height: 108,
        decoration: const BoxDecoration(
            color: Color(0xFFE3E5FB), shape: BoxShape.circle),
        child: Center(
          child: Container(
            width: 78,
            height: 78,
            decoration:
                const BoxDecoration(color: _biru, shape: BoxShape.circle),
            child: const Icon(Icons.check_rounded,
                color: Colors.white, size: 42),
          ),
        ),
      ),
    );
  }

  BoxDecoration _dekor() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: _garis),
    );
  }

  Widget _kartuTimer() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
      decoration: _dekor(),
      child: Column(
        children: [
          const Text('TOTAL SISA WAKTU SEKARANG',
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                  color: _teksKedua)),
          const SizedBox(height: 4),
          FittedBox(
            child: Text(_hitungMundur,
                style: const TextStyle(
                    fontSize: 44,
                    fontWeight: FontWeight.w900,
                    color: _biru)),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            decoration: BoxDecoration(
              color: _biruMuda,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.timer_outlined, size: 16, color: _biru),
                const SizedBox(width: 6),
                Text.rich(
                  TextSpan(
                    style: const TextStyle(fontSize: 13, color: _teksUtama),
                    children: [
                      const TextSpan(text: 'Berakhir pukul '),
                      TextSpan(
                          text: '$_jamSelesai WIB',
                          style:
                              const TextStyle(fontWeight: FontWeight.w800)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _kartuRincian() {
    Widget baris(String kiri, Widget kanan, {bool garis = true}) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          border: garis
              ? const Border(bottom: BorderSide(color: _garis))
              : null,
        ),
        child: Row(
          children: [
            Text(kiri,
                style: const TextStyle(fontSize: 13, color: _teksKedua)),
            const SizedBox(width: 12),
            Expanded(
              child: Align(alignment: Alignment.centerRight, child: kanan),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: _dekor(),
      child: Column(
        children: [
          baris(
            'Nomor Meja',
            Text.rich(
              TextSpan(
                style: const TextStyle(fontSize: 13, color: _teksUtama),
                children: [
                  TextSpan(
                      text: '$_noMeja • $_tipeMeja',
                      style: const TextStyle(fontWeight: FontWeight.w800)),
                ],
              ),
              textAlign: TextAlign.right,
            ),
          ),
          baris(
            'Jadwal Baru',
            Text.rich(
              TextSpan(
                style: const TextStyle(fontSize: 13, color: _teksUtama),
                children: [
                  TextSpan(
                      text: 'Selesai $_jamSelesai WIB ',
                      style: const TextStyle(fontWeight: FontWeight.w800)),
                  TextSpan(
                      text: '(Total $_totalJam)',
                      style: const TextStyle(color: _biru)),
                ],
              ),
              textAlign: TextAlign.right,
            ),
          ),
          baris(
            'No. Transaksi',
            GestureDetector(
              onTap: _salinTransaksi,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(_noTransaksi,
                        style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: _biru)),
                  ),
                  const SizedBox(width: 6),
                  const Icon(Icons.copy_rounded, size: 14, color: _biru),
                ],
              ),
            ),
          ),
          baris(
            'Total Bayar',
            Wrap(
              alignment: WrapAlignment.end,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 4,
              children: [
                Text(_rupiah(_total),
                    style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                        color: _teksUtama)),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _lunas ? _hijauMuda : const Color(0xFFFEF3C7),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${_lunas ? 'Lunas' : 'Menunggu'} ($_metode)',
                    style: TextStyle(
                        fontSize: 11.5,
                        color: _lunas ? _hijau : const Color(0xFFB45309)),
                  ),
                ),
              ],
            ),
            garis: false,
          ),
        ],
      ),
    );
  }
}