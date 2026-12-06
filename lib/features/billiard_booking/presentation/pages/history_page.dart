import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../../application/services/auth_session.dart';
import 'booking_page.dart';
import 'meja_foto.dart';
import 'payment_success_page.dart';

// ============================================================
// RIWAYAT & E-RECEIPT
// Data dari API: /reservasi (milik user login), /meja, /pembayaran
// ============================================================

class _Riwayat {
  final int id;
  final int mejaId;
  final DateTime mulai;
  final DateTime selesai;
  final String jamMulai;
  final String jamSelesai;
  final int durasi;
  final int total;
  final String statusApi;
  final String namaMeja;
  final String tipeMeja;
  final bool lunas;
  final String kategori; // 'Aktif', 'Selesai', 'Dibatalkan'

  const _Riwayat({
    required this.id,
    required this.mejaId,
    required this.mulai,
    required this.selesai,
    required this.jamMulai,
    required this.jamSelesai,
    required this.durasi,
    required this.total,
    required this.statusApi,
    required this.namaMeja,
    required this.tipeMeja,
    required this.lunas,
    required this.kategori,
  });
}

class HistoryPage extends StatefulWidget {
  /// Dipertahankan supaya pemanggilan lama HistoryPage(notifier: ...) tetap valid.
  final Object? notifier;

  /// Dipanggil saat "Booking Lagi" ditekan. Kalau null, halaman Booking dibuka.
  final VoidCallback? onBookAgain;

  /// Tampilkan header (logo, lonceng, profil) di dalam halaman ini.
  final bool showHeader;

  const HistoryPage({
    super.key,
    this.notifier,
    this.onBookAgain,
    this.showHeader = true,
  });

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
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

  // Warna
  static const Color _bg = Color(0xFFFBF8FF);
  static const Color _biru = Color(0xFF0A14E6);
  static const Color _biruMuda = Color(0xFFE7EAFA);
  static const Color _teksUtama = Color(0xFF111318);
  static const Color _teksKedua = Color(0xFF5D6475);
  static const Color _garis = Color(0xFFE9E7F5);
  static const Color _hijau = Color(0xFF16A34A);
  static const Color _hijauMuda = Color(0xFFE6F7EC);
  static const Color _merah = Color(0xFFDC2626);
  static const Color _merahMuda = Color(0xFFFEE2E2);
  static const Color _kuning = Color(0xFFB45309);
  static const Color _kuningMuda = Color(0xFFFEF3C7);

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

  List<_Riwayat> _semua = [];
  bool _loading = true;
  String? _error;

  String _tab = 'Selesai'; // Aktif, Selesai, Dibatalkan
  bool _hanyaBulanIni = false;
  bool _cari = false;
  String _kataCari = '';
  int? _sedangProses;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  // ------------------------------------------------------------
  // AMBIL DATA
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

  Future<List<Map<String, dynamic>>> _ambil(
    String endpoint, {
    bool wajib = false,
  }) async {
    try {
      final r = await _dio.get(endpoint);
      return _daftar(r.data);
    } on DioException {
      if (wajib) rethrow;
      return [];
    }
  }

  Future<void> _muat() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final hasil = await Future.wait([
        _ambil('/reservasi', wajib: true),
        _ambil('/meja'),
        _ambil('/pembayaran'),
      ]);
      final reservasi = hasil[0];
      final meja = hasil[1];
      final bayar = hasil[2];

      final uid = AuthSession.userId;
      final milik = uid == null
          ? reservasi
          : reservasi.where((r) => '${r['user_id']}' == '$uid').toList();

      final mapMeja = <String, Map<String, dynamic>>{
        for (final m in meja) '${m['id']}': m,
      };
      final idLunas = <String>{
        for (final b in bayar)
          if ('${b['status_bayar']}'.toLowerCase().contains('lunas'))
            '${b['reservasi_id']}',
      };

      final list = <_Riwayat>[];
      for (final r in milik) {
        final item = _ubah(r, mapMeja, idLunas);
        if (item != null) list.add(item);
      }
      list.sort((a, b) => b.mulai.compareTo(a.mulai));

      if (!mounted) return;
      setState(() {
        _semua = list;
        _loading = false;
      });
    } on DioException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = _pesan(e);
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = '$e';
        _loading = false;
      });
    }
  }

  String _pesan(DioException e) {
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      return 'Koneksi terlalu lambat, coba lagi.';
    }
    if (e.type == DioExceptionType.connectionError) {
      return 'Tidak bisa tersambung ke server. Cek internet kamu.';
    }
    final kode = e.response?.statusCode;
    return kode == null
        ? (e.message ?? 'Terjadi kesalahan')
        : 'Server menjawab kode $kode';
  }

  String _dua(int n) => n.toString().padLeft(2, '0');

  _Riwayat? _ubah(
    Map<String, dynamic> r,
    Map<String, Map<String, dynamic>> mapMeja,
    Set<String> idLunas,
  ) {
    final id = int.tryParse('${r['id']}');
    if (id == null) return null;

    final tglStr = '${r['tanggal_main'] ?? ''}';
    if (tglStr.length < 10) return null;
    final tgl = DateTime.tryParse(tglStr.substring(0, 10));
    if (tgl == null) return null;

    final jamStr = '${r['jam_mulai'] ?? '00:00'}';
    final bagian = jamStr.split(':');
    final jam = int.tryParse(bagian.first) ?? 0;
    final menit = bagian.length > 1 ? (int.tryParse(bagian[1]) ?? 0) : 0;
    final durasi = int.tryParse('${r['durasi_jam']}') ?? 1;

    final mulai = DateTime(tgl.year, tgl.month, tgl.day, jam, menit);
    final selesai = mulai.add(Duration(hours: durasi));

    final status = '${r['status'] ?? ''}'.toLowerCase();
    final batal = status.contains('batal') || status.contains('cancel');
    final tandaiSelesai =
        status.contains('selesai') ||
        status.contains('done') ||
        status.contains('complete');

    String kategori;
    if (batal) {
      kategori = 'Dibatalkan';
    } else if (tandaiSelesai || DateTime.now().isAfter(selesai)) {
      kategori = 'Selesai';
    } else {
      kategori = 'Aktif';
    }

    final mejaId = int.tryParse('${r['meja_id']}') ?? 0;
    final m = mapMeja['$mejaId'];
    String namaMeja = 'Meja $mejaId';
    String tipe = '-';
    if (m != null) {
      final no = '${m['no_meja'] ?? ''}'.trim();
      if (no.isNotEmpty) {
        namaMeja = no.toLowerCase().contains('meja') ? no : 'Meja $no';
      }
      final t = '${m['tipe_meja'] ?? ''}'.trim();
      if (t.isNotEmpty) tipe = t;
    }

    final lunas =
        idLunas.contains('$id') ||
        status.contains('paid') ||
        status.contains('lunas') ||
        tandaiSelesai;

    return _Riwayat(
      id: id,
      mejaId: mejaId,
      mulai: mulai,
      selesai: selesai,
      jamMulai: '${_dua(mulai.hour)}:${_dua(mulai.minute)}',
      jamSelesai: '${_dua(selesai.hour)}:${_dua(selesai.minute)}',
      durasi: durasi,
      total: int.tryParse('${r['total_harga']}') ?? 0,
      statusApi: status,
      namaMeja: namaMeja,
      tipeMeja: tipe,
      lunas: lunas,
      kategori: kategori,
    );
  }

  // ------------------------------------------------------------
  // FILTER
  // ------------------------------------------------------------
  bool _bulanIni(_Riwayat r) {
    final n = DateTime.now();
    return r.mulai.year == n.year && r.mulai.month == n.month;
  }

  bool _cocokCari(_Riwayat r) {
    if (_kataCari.trim().isEmpty) return true;
    final k = _kataCari.toLowerCase();
    return r.namaMeja.toLowerCase().contains(k) ||
        r.tipeMeja.toLowerCase().contains(k);
  }

  List<_Riwayat> get _perTab =>
      _semua.where((r) => r.kategori == _tab).toList();

  List<_Riwayat> get _tampil => _perTab
      .where((r) => (!_hanyaBulanIni || _bulanIni(r)) && _cocokCari(r))
      .toList();

  int _hitung(String k) => _semua.where((r) => r.kategori == k).length;

  // ------------------------------------------------------------
  // AKSI
  // ------------------------------------------------------------
  void _toast(String pesan) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(pesan), behavior: SnackBarBehavior.floating),
    );
  }

  void _bukaReceipt(_Riwayat r) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => PaymentSuccessPage(reservasiId: r.id)),
    );
  }

  void _bookingLagi(_Riwayat r) {
    if (widget.onBookAgain != null) {
      widget.onBookAgain!();
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BookingPage(
          initialTableId: r.mejaId,
          initialDurationHours: r.durasi,
        ),
      ),
    );
  }

  Future<void> _batalkan(_Riwayat r) async {
    final ya = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Batalkan Booking?'),
        content: Text(
          '${r.namaMeja} • ${r.jamMulai} - ${r.jamSelesai} WIB akan dibatalkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Tidak'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Ya, Batalkan'),
          ),
        ],
      ),
    );
    if (ya != true) return;

    setState(() => _sedangProses = r.id);
    try {
      await _dio.put(
        '/reservasi/${r.id}',
        data: {
          'user_id': AuthSession.userId,
          'meja_id': r.mejaId,
          'tanggal_main':
              '${r.mulai.year}-${_dua(r.mulai.month)}-${_dua(r.mulai.day)}',
          'jam_mulai': r.jamMulai,
          'durasi_jam': r.durasi,
          'total_harga': r.total,
          'status': 'batal',
        },
      );
      _toast('Booking dibatalkan');
      await _muat();
    } on DioException catch (e) {
      _toast('Gagal membatalkan: ${_pesan(e)}');
    }
    if (mounted) setState(() => _sedangProses = null);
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

  String _tanggal(DateTime d) => '${d.day} ${_bulan[d.month - 1]} ${d.year}';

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
            if (widget.showHeader) _header(),
            Expanded(
              child: RefreshIndicator(
                color: _biru,
                onRefresh: _muat,
                child: _isi(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _header() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          const Icon(Icons.sports_bar_rounded, color: _biru, size: 22),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              'BILLIARDZ',
              style: TextStyle(
                color: _biru,
                fontSize: 17,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.5,
              ),
            ),
          ),
          const Icon(Icons.notifications_none_rounded, color: _teksUtama),
          const SizedBox(width: 12),
          const CircleAvatar(
            radius: 16,
            backgroundColor: _biru,
            child: Icon(Icons.person, size: 18, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _isi() {
    final list = _tampil;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
      children: [
        _judul(),
        if (_cari) ...[
          const SizedBox(height: 10),
          TextField(
            autofocus: true,
            onChanged: (v) => setState(() => _kataCari = v),
            style: const TextStyle(color: _teksUtama, fontSize: 14),
            cursorColor: _biru,
            decoration: InputDecoration(
              hintText: 'Cari nama atau tipe meja',
              hintStyle: const TextStyle(color: _teksKedua, fontSize: 13),
              prefixIcon: const Icon(Icons.search, color: _teksKedua, size: 20),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: _garis),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: _garis),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: _biru, width: 1.4),
              ),
            ),
          ),
        ],
        const SizedBox(height: 14),
        _tabs(),
        const SizedBox(height: 12),
        _filterBaris(),
        const SizedBox(height: 12),
        if (_loading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 48),
            child: Center(child: CircularProgressIndicator(color: _biru)),
          )
        else if (_error != null)
          _kotakError()
        else if (list.isEmpty)
          _kosong()
        else
          ...list.map(_kartu),
        const SizedBox(height: 12),
        const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.support_agent_rounded, size: 16, color: _biru),
            SizedBox(width: 6),
            Flexible(
              child: Text(
                'Kendala Meja? Hubungi Floor Manager via WhatsApp',
                textAlign: TextAlign.center,
                style: TextStyle(color: _biru, fontSize: 12),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _judul() {
    return Row(
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'ARSIP TRANSAKSI',
                style: TextStyle(
                  color: _biru,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Riwayat & E-Receipt',
                style: TextStyle(
                  color: _teksUtama,
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
        _ikonBulat(
          _cari ? Icons.close_rounded : Icons.search_rounded,
          () => setState(() {
            _cari = !_cari;
            if (!_cari) _kataCari = '';
          }),
        ),
        const SizedBox(width: 8),
        _ikonBulat(Icons.download_rounded, () {
          _toast('Pilih transaksi lalu tekan E-Receipt untuk melihat bukti.');
        }),
      ],
    );
  }

  Widget _ikonBulat(IconData ikon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: const BoxDecoration(
          color: _biruMuda,
          shape: BoxShape.circle,
        ),
        child: Icon(ikon, color: _teksUtama, size: 22),
      ),
    );
  }

  Widget _tabs() {
    const daftar = ['Aktif', 'Selesai', 'Dibatalkan'];
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: _biruMuda,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: daftar.map((k) {
          final aktif = _tab == k;
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _tab = k),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 11),
                decoration: BoxDecoration(
                  color: aktif ? _biru : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Text(
                  '$k (${_hitung(k)})',
                  style: TextStyle(
                    color: aktif ? Colors.white : _teksKedua,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _filterBaris() {
    final semua = _perTab.length;
    final bulanIni = _perTab.where(_bulanIni).length;

    Widget chip(String teks, bool aktif, VoidCallback onTap) {
      return GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            color: aktif ? _biru : _biruMuda,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            teks,
            style: TextStyle(
              color: aktif ? Colors.white : _teksKedua,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      );
    }

    return Row(
      children: [
        chip(
          'Semua ($semua)',
          !_hanyaBulanIni,
          () => setState(() => _hanyaBulanIni = false),
        ),
        const SizedBox(width: 8),
        chip(
          'Bulan Ini ($bulanIni)',
          _hanyaBulanIni,
          () => setState(() => _hanyaBulanIni = true),
        ),
        const Spacer(),
        const Text(
          'Diurutkan: Terbaru',
          style: TextStyle(
            color: _teksKedua,
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _kotakError() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _dekor(),
      child: Column(
        children: [
          const Icon(Icons.cloud_off_rounded, color: _teksKedua, size: 40),
          const SizedBox(height: 8),
          const Text(
            'Gagal memuat riwayat',
            style: TextStyle(
              color: _teksUtama,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _error ?? '',
            textAlign: TextAlign.center,
            style: const TextStyle(color: _teksKedua, fontSize: 12),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: _muat,
            style: ElevatedButton.styleFrom(
              backgroundColor: _biru,
              foregroundColor: Colors.white,
            ),
            child: const Text('Coba lagi'),
          ),
        ],
      ),
    );
  }

  Widget _kosong() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
      decoration: _dekor(),
      child: Column(
        children: [
          const Icon(Icons.receipt_long_outlined, color: _teksKedua, size: 44),
          const SizedBox(height: 10),
          Text(
            'Belum ada transaksi ${_tab.toLowerCase()}',
            style: const TextStyle(
              color: _teksUtama,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Tarik layar ke bawah untuk memuat ulang.',
            style: TextStyle(color: _teksKedua, fontSize: 12),
          ),
        ],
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

  Widget _kartu(_Riwayat r) {
    Color warnaStatus;
    Color latarStatus;
    String teksStatus;
    switch (r.kategori) {
      case 'Selesai':
        warnaStatus = _hijau;
        latarStatus = _hijauMuda;
        teksStatus = 'Selesai';
        break;
      case 'Dibatalkan':
        warnaStatus = _merah;
        latarStatus = _merahMuda;
        teksStatus = 'Dibatalkan';
        break;
      default:
        warnaStatus = _kuning;
        latarStatus = _kuningMuda;
        teksStatus = 'Aktif';
    }

    final sibuk = _sedangProses == r.id;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: _dekor(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.calendar_today_outlined,
                size: 15,
                color: _teksKedua,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${_tanggal(r.mulai)} • ${r.jamMulai} - ${r.jamSelesai} WIB',
                  style: const TextStyle(
                    color: _teksKedua,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: latarStatus,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.circle, size: 6, color: warnaStatus),
                    const SizedBox(width: 5),
                    Text(
                      teksStatus,
                      style: TextStyle(
                        color: warnaStatus,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              fotoMejaKartu(
                '${r.tipeMeja} ${r.namaMeja}',
                id: r.mejaId,
                width: 56,
                height: 56,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  '${r.namaMeja} • ${r.tipeMeja}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: _teksUtama,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    _rupiah(r.total),
                    style: const TextStyle(
                      color: _teksUtama,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    r.kategori == 'Dibatalkan'
                        ? 'BATAL'
                        : (r.lunas ? 'LUNAS' : 'BELUM BAYAR'),
                    style: TextStyle(
                      color: r.kategori == 'Dibatalkan'
                          ? _merah
                          : (r.lunas ? _biru : _kuning),
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(Icons.location_on_outlined, size: 16, color: _biru),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Billiardz Senayan • ${r.tipeMeja} • ${r.durasi} Jam',
                  style: const TextStyle(color: _teksKedua, fontSize: 13),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: _garis),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _tombolKiri(r, sibuk)),
              const SizedBox(width: 10),
              Expanded(child: _tombolKanan(r)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _tombolKiri(_Riwayat r, bool sibuk) {
    if (r.kategori == 'Aktif') {
      return _tombol(
        sibuk ? 'Memproses...' : 'Batalkan',
        Icons.close_rounded,
        sibuk ? null : () => _batalkan(r),
        biru: false,
      );
    }
    if (r.kategori == 'Dibatalkan') {
      return _tombol(
        'Lihat Invoice',
        Icons.description_outlined,
        () => _bukaReceipt(r),
        biru: false,
      );
    }
    return _tombol(
      'Unduh E-Receipt',
      Icons.receipt_long_outlined,
      () => _bukaReceipt(r),
      biru: false,
    );
  }

  Widget _tombolKanan(_Riwayat r) {
    if (r.kategori == 'Aktif') {
      return _tombol(
        'Lihat Invoice',
        Icons.description_outlined,
        () => _bukaReceipt(r),
        biru: true,
      );
    }
    return _tombol(
      'Booking Lagi',
      Icons.replay_rounded,
      () => _bookingLagi(r),
      biru: true,
    );
  }

  Widget _tombol(
    String teks,
    IconData ikon,
    VoidCallback? onTap, {
    required bool biru,
  }) {
    return SizedBox(
      height: 46,
      child: ElevatedButton.icon(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: biru ? _biru : _biruMuda,
          foregroundColor: biru ? Colors.white : _teksUtama,
          disabledBackgroundColor: _biruMuda,
          disabledForegroundColor: _teksKedua,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        icon: Icon(ikon, size: 18),
        label: Flexible(
          child: Text(
            teks,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800),
          ),
        ),
      ),
    );
  }
}
