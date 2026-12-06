import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../../application/services/auth_session.dart';
import '../../application/services/membership_service.dart';
import '../../application/services/wallet_store.dart';
import 'payment_success_page.dart';
import 'meja_foto.dart';

class PaymentLine {
  final String label;
  final int amount;
  const PaymentLine(this.label, this.amount);
}

class _Metode {
  final String nama;
  final String simpan;
  final String ket;
  final String? tag;
  final IconData ikon;
  const _Metode(this.nama, this.simpan, this.ket, this.tag, this.ikon);
}

class PaymentPage extends StatefulWidget {
  final int mejaId;
  final String namaMeja;
  final String kategori;
  final String deskripsi;
  final String tanggal;
  final String jamMulai;
  final int durasiJam;
  final int biayaMeja;
  final int diskonDurasi;
  final List<PaymentLine> tambahan;
  final String? perlengkapan;
  final String? perlengkapanDetail;

  const PaymentPage({
    super.key,
    required this.mejaId,
    required this.namaMeja,
    required this.kategori,
    required this.deskripsi,
    required this.tanggal,
    required this.jamMulai,
    required this.durasiJam,
    required this.biayaMeja,
    this.diskonDurasi = 0,
    this.tambahan = const [],
    this.perlengkapan,
    this.perlengkapanDetail,
  });

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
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

  static const Color _bg = Color(0xFFF8F8FD);
  static const Color _biru = Color(0xFF0000C8);
  static const Color _biruMuda = Color(0xFFE7EAFA);
  static const Color _tonal = Color(0xFFF1F1FA);
  static const Color _teksUtama = Color(0xFF14142B);
  static const Color _teksKedua = Color(0xFF5D6475);
  static const Color _garis = Color(0xFFE9E7F5);
  static const Color _merah = Color(0xFFDC2626);

  static const List<_Metode> _metodeList = [
    _Metode(
      'Billiardz Pay',
      'Saldo',
      '',
      'Cepat',
      Icons.account_balance_wallet_rounded,
    ),
    _Metode(
      'QRIS Instant',
      'QRIS',
      'GoPay, OVO, ShopeePay, Dana, BCA',
      'Semua E-Wallet',
      Icons.qr_code_2_rounded,
    ),
    _Metode(
      'Virtual Account',
      'VA',
      'BCA, Mandiri, BRI, BNI 24 Jam',
      null,
      Icons.account_balance_rounded,
    ),
  ];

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

  int _metodeIdx = 1;
  bool _busy = false;
  int _diskonMember = 0;
  String _levelMember = '';
  int _sisaDetik = 15 * 60;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_sisaDetik > 0) setState(() => _sisaDetik--);
    });
    _muatMember();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _muatMember() async {
    final uid = AuthSession.userId;
    if (uid == null) return;
    try {
      final m = await MembershipService().getMembership(uid);
      if (m != null && mounted) {
        setState(() {
          _diskonMember = m.diskonPersen;
          _levelMember = m.level;
          if (_saldoCukup) _metodeIdx = 0;
        });
      }
    } catch (_) {}
  }

  int get _setelahDurasi {
    final v = widget.biayaMeja - widget.diskonDurasi;
    return v < 0 ? 0 : v;
  }

  int get _hematMember => (_setelahDurasi * _diskonMember / 100).round();

  int get _biayaTambahan =>
      widget.tambahan.fold<int>(0, (a, b) => a + b.amount);

  int get _total => _setelahDurasi - _hematMember + _biayaTambahan;

  bool get _expired => _sisaDetik <= 0;

  bool get _saldoCukup => WalletStore.saldo >= _total;

  String get _namaMember =>
      _levelMember.isEmpty ? 'Member' : '$_levelMember Member';

  String _dua(int n) => n.toString().padLeft(2, '0');

  String _rupiah(int v) {
    final s = v.abs().toString();
    final b = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
      b.write(s[i]);
    }
    return 'Rp $b';
  }

  String get _hitungMundur =>
      '${_dua(_sisaDetik ~/ 60)}:${_dua(_sisaDetik % 60)}';

  String get _jamSelesai {
    final bag = widget.jamMulai.split(':');
    final h = int.tryParse(bag.first) ?? 0;
    final m = bag.length > 1 ? bag[1] : '00';
    return '${_dua((h + widget.durasiJam) % 24)}:$m';
  }

  String get _teksTanggal {
    final d = DateTime.tryParse(widget.tanggal);
    if (d == null) return widget.tanggal;
    final n = DateTime.now();
    final hariIni = d.year == n.year && d.month == n.month && d.day == n.day;
    final t = '${d.day} ${_bulan[d.month - 1]} ${d.year}';
    return hariIni ? 'Hari ini, $t' : t;
  }

  void _toast(String pesan) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(pesan), behavior: SnackBarBehavior.floating),
    );
  }

  String _pesan(DioException e) {
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      return 'koneksi terlalu lambat';
    }
    if (e.type == DioExceptionType.connectionError) {
      return 'tidak bisa tersambung ke server';
    }
    final kode = e.response?.statusCode;
    return kode == null
        ? (e.message ?? 'kesalahan')
        : 'server menjawab kode $kode';
  }

  void _topUp() {
    const pilihan = [50000, 100000, 200000, 500000];
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Top Up Billiardz Pay',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: _teksUtama,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Saldo sekarang ${_rupiah(WalletStore.saldo)}',
                style: const TextStyle(fontSize: 12, color: _teksKedua),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final n in pilihan)
                    ActionChip(
                      label: Text(_rupiah(n)),
                      onPressed: () {
                        setState(() {
                          WalletStore.saldo += n;
                          if (_saldoCukup) _metodeIdx = 0;
                        });
                        Navigator.pop(ctx);
                        _toast('Saldo bertambah ${_rupiah(n)}');
                      },
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _pilihMetode(int i) {
    setState(() => _metodeIdx = i);
    if (i == 0 && !_saldoCukup) {
      _toast('Saldo belum cukup. Top up dulu atau pilih metode lain.');
    }
  }

  Future<bool> _konfirmasiEksternal() async {
    final m = _metodeList[_metodeIdx];
    final ya = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(m.nama),
        content: Text(
          _metodeIdx == 1
              ? 'Scan QRIS dari e-wallet kamu untuk membayar ${_rupiah(_total)}.\n\n(Simulasi: tekan "Saya Sudah Bayar" untuk melanjutkan.)'
              : 'Transfer ${_rupiah(_total)} ke Virtual Account yang dikirim ke kamu.\n\n(Simulasi: tekan "Saya Sudah Bayar" untuk melanjutkan.)',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Saya Sudah Bayar'),
          ),
        ],
      ),
    );
    return ya == true;
  }

  Future<int> _buatReservasi(int userId) async {
    final r = await _dio.post(
      '/reservasi',
      data: {
        'user_id': userId,
        'meja_id': widget.mejaId,
        'tanggal_main': widget.tanggal,
        'jam_mulai': widget.jamMulai,
        'durasi_jam': widget.durasiJam,
        'total_harga': _total,
        'status': 'pending',
      },
    );

    dynamic data = r.data;
    if (data is Map && data['data'] is Map) data = data['data'];
    if (data is Map) {
      final id = int.tryParse('${data['id']}');
      if (id != null && id > 0) return id;
    }

    final semua = await _dio.get('/reservasi');
    dynamic isi = semua.data;
    if (isi is Map && isi['data'] is List) isi = isi['data'];
    if (isi is List) {
      for (int i = isi.length - 1; i >= 0; i--) {
        final x = isi[i];
        if (x is Map &&
            '${x['user_id']}' == '$userId' &&
            '${x['meja_id']}' == '${widget.mejaId}' &&
            '${x['jam_mulai']}' == widget.jamMulai &&
            '${x['tanggal_main']}'.startsWith(widget.tanggal)) {
          final id = int.tryParse('${x['id']}');
          if (id != null) return id;
        }
      }
    }
    throw Exception('ID reservasi tidak ditemukan');
  }

  Future<void> _bayar() async {
    if (_busy) return;
    if (_expired) {
      _toast('Waktu pembayaran habis. Silakan booking ulang.');
      return;
    }
    if (_metodeIdx == 0 && !_saldoCukup) {
      _toast('Saldo belum cukup. Top up dulu atau pilih metode lain.');
      return;
    }
    if (_metodeIdx != 0) {
      final ok = await _konfirmasiEksternal();
      if (!ok || !mounted) return;
    }

    setState(() => _busy = true);

    final userId = AuthSession.userId ?? 1;
    final metode = _metodeList[_metodeIdx].simpan;
    final total = _total;
    final n = DateTime.now();
    final hariIni = '${n.year}-${_dua(n.month)}-${_dua(n.day)}';

    try {
      final id = await _buatReservasi(userId);

      try {
        await _dio.post(
          '/pembayaran',
          data: {
            'reservasi_id': id,
            'metode_bayar': metode,
            'jumlah_bayar': total,
            'tanggal_bayar': hariIni,
            'status_bayar': 'lunas',
          },
        );

        await _dio.put(
          '/reservasi/$id',
          data: {
            'user_id': userId,
            'meja_id': widget.mejaId,
            'tanggal_main': widget.tanggal,
            'jam_mulai': widget.jamMulai,
            'durasi_jam': widget.durasiJam,
            'total_harga': total,
            'status': 'paid',
          },
        );

        await _dio.post(
          '/riwayat',
          data: {
            'user_id': userId,
            'meja_id': widget.mejaId,
            'reservasi_id': id,
            'tanggal_main': widget.tanggal,
            'durasi_jam': widget.durasiJam,
            'total_bayar': total,
            'metode_bayar': metode,
            'status': 'selesai',
          },
        );

        if (_metodeIdx == 0) WalletStore.saldo -= total;
      } on DioException catch (e) {
        _toast(
          'Booking tersimpan, tetapi pembayaran/riwayat gagal: ${_pesan(e)}',
        );
      }

      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => PaymentSuccessPage(
            reservasiId: id,
            perlengkapan: widget.perlengkapan,
            perlengkapanDetail: widget.perlengkapanDetail,
            sisaSaldo: _metodeIdx == 0 ? WalletStore.saldo : null,
          ),
        ),
      );
      return;
    } on DioException catch (e) {
      _toast('Pembayaran gagal: ${_pesan(e)}');
    } catch (e) {
      _toast('Pembayaran gagal: ${'$e'.replaceFirst('Exception: ', '')}');
    }

    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Column(
          children: [
            _appBar(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                children: [
                  _kartuKonfirmasi(),
                  const SizedBox(height: 16),
                  _kartuMeja(),
                  const SizedBox(height: 22),
                  const Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Metode Pembayaran',
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            color: _teksUtama,
                          ),
                        ),
                      ),
                      Text(
                        'Pilih salah satu',
                        style: TextStyle(fontSize: 12, color: _teksKedua),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  for (int i = 0; i < _metodeList.length; i++) _kartuMetode(i),
                  const SizedBox(height: 14),
                  _kartuRincian(),
                  const SizedBox(height: 14),
                  _infoAman(),
                ],
              ),
            ),
            _barBawah(),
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
            onPressed: _busy ? null : () => Navigator.of(context).pop(),
            icon: const Icon(
              Icons.arrow_back_rounded,
              color: _teksUtama,
              size: 26,
            ),
          ),
          const Expanded(
            child: Text(
              'Pembayaran',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w800,
                color: _teksUtama,
              ),
            ),
          ),
          GestureDetector(
            onTap: () => _toast('Pembayaran aman & terenkripsi standar ISO.'),
            child: Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(
                color: _biruMuda,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.lock_outline_rounded,
                color: _biru,
                size: 20,
              ),
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
    );
  }

  BoxDecoration _dekor({bool pilih = false}) {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: pilih ? _biru : _garis, width: pilih ? 1.6 : 1),
      boxShadow: [
        BoxShadow(
          color: _biru.withValues(alpha: 0.05),
          blurRadius: 14,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }

  Widget _chip(String teks, Color latar, Color warna, {double ukuran = 10.5}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: latar,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        teks,
        style: TextStyle(
          fontSize: ukuran,
          fontWeight: FontWeight.w800,
          color: warna,
        ),
      ),
    );
  }

  Widget _kartuKonfirmasi() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFEEEFFB),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              color: _biru,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.credit_card_rounded,
              color: Colors.white,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Konfirmasi & Bayar',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: _teksUtama,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _expired
                      ? 'Waktu pembayaran habis'
                      : 'Selesaikan dalam $_hitungMundur menit',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: _expired ? _merah : _teksKedua,
                  ),
                ),
              ],
            ),
          ),
          _chip('TAHAP AKHIR', _biruMuda, _biru, ukuran: 10),
        ],
      ),
    );
  }

  Widget _kartuMeja() {
    final adaPerlengkapan = widget.perlengkapan != null;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _dekor(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'MEJA PILIHAN',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                    color: _biru,
                  ),
                ),
              ),
              _chip(widget.kategori, _biruMuda, _teksKedua),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            widget.namaMeja,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: _teksUtama,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            widget.deskripsi,
            style: const TextStyle(fontSize: 12.5, color: _teksKedua),
          ),
          const SizedBox(height: 12),
          fotoMejaKartu(
            widget.kategori,
            id: widget.mejaId,
            width: double.infinity,
            height: 140,
          ),
          const SizedBox(height: 14),
          _barisInfo(
            Icons.calendar_today_outlined,
            _teksTanggal,
            '${widget.jamMulai} - $_jamSelesai WIB (${widget.durasiJam} Jam)',
          ),
          if (adaPerlengkapan) ...[
            const SizedBox(height: 10),
            _barisInfo(
              Icons.sports_gymnastics_rounded,
              widget.perlengkapan!,
              widget.perlengkapanDetail ?? '',
            ),
          ],
          if (_diskonMember > 0) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFE0E2FA),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.workspace_premium_rounded,
                    size: 18,
                    color: _biru,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '$_namaMember Privilege',
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: _biru,
                      ),
                    ),
                  ),
                  Text(
                    'HEMAT $_diskonMember%',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: _biru,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _barisInfo(IconData ikon, String judul, String sub) {
    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: _tonal,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(ikon, size: 20, color: _biru),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                judul,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: _teksUtama,
                ),
              ),
              if (sub.isNotEmpty)
                Text(
                  sub,
                  style: const TextStyle(fontSize: 12.5, color: _teksKedua),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _kartuMetode(int i) {
    final m = _metodeList[i];
    final dipilih = _metodeIdx == i;
    final saldoMetode = i == 0;
    final cukup = _saldoCukup;

    Widget sub;
    if (saldoMetode) {
      sub = Wrap(
        spacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            'Saldo: ${_rupiah(WalletStore.saldo)}',
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: _teksUtama,
            ),
          ),
          Text(
            cukup ? '• Mencukupi' : '• Tidak cukup',
            style: TextStyle(fontSize: 12.5, color: cukup ? _biru : _merah),
          ),
        ],
      );
    } else {
      sub = Text(
        m.ket,
        style: const TextStyle(fontSize: 12.5, color: _teksKedua),
      );
    }

    return GestureDetector(
      onTap: () => _pilihMetode(i),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: _dekor(pilih: dipilih),
        child: Row(
          children: [
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: saldoMetode ? _biru : _tonal,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                m.ikon,
                color: saldoMetode ? Colors.white : _teksUtama,
                size: 26,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        m.nama,
                        style: const TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                          color: _teksUtama,
                        ),
                      ),
                      if (m.tag != null)
                        _chip(m.tag!, _biruMuda, _teksKedua, ukuran: 10),
                    ],
                  ),
                  const SizedBox(height: 3),
                  sub,
                  if (saldoMetode && !cukup)
                    GestureDetector(
                      onTap: _topUp,
                      child: const Padding(
                        padding: EdgeInsets.only(top: 4),
                        child: Text(
                          'Top Up saldo',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            color: _biru,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: dipilih ? _biru : _biruMuda,
                shape: BoxShape.circle,
              ),
              child: dipilih
                  ? const Icon(
                      Icons.check_rounded,
                      size: 16,
                      color: Colors.white,
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _kartuRincian() {
    Widget baris(
      String kiri,
      String kanan, {
      Color warnaKiri = _teksUtama,
      Color warnaKanan = _teksUtama,
      bool tebal = false,
    }) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Expanded(
              child: Text(
                kiri,
                style: TextStyle(fontSize: 14.5, color: warnaKiri),
              ),
            ),
            Text(
              kanan,
              style: TextStyle(
                fontSize: 14.5,
                color: warnaKanan,
                fontWeight: tebal ? FontWeight.w800 : FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: _dekor(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Rincian Pembayaran',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              color: _teksUtama,
            ),
          ),
          const SizedBox(height: 8),
          baris(
            'Sewa Meja ${widget.kategori} (${widget.durasiJam} Jam)',
            _rupiah(widget.biayaMeja),
          ),
          for (final t in widget.tambahan) baris(t.label, _rupiah(t.amount)),
          if (widget.diskonDurasi > 0)
            baris(
              'Diskon Paket Durasi',
              '-${_rupiah(widget.diskonDurasi)}',
              warnaKiri: _biru,
              warnaKanan: _biru,
              tebal: true,
            ),
          if (_diskonMember > 0)
            baris(
              'Diskon $_namaMember (-$_diskonMember%)',
              '-${_rupiah(_hematMember)}',
              warnaKiri: _biru,
              warnaKanan: _biru,
              tebal: true,
            ),
          baris(
            'Biaya Layanan & Reservasi',
            'GRATIS',
            warnaKanan: _biru,
            tebal: true,
          ),
          const Divider(height: 24, color: _garis),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Total Tagihan',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: _teksUtama,
                  ),
                ),
              ),
              Text(
                _rupiah(_total),
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: _biru,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _infoAman() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFEEEFFB),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              color: _biruMuda,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.verified_user_outlined,
              color: _teksUtama,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Text(
              'Pembayaran aman & terenkripsi standar ISO. Meja otomatis aktif dan lampu meja dinyalakan setelah verifikasi selesai.',
              style: TextStyle(fontSize: 12.5, color: _teksKedua, height: 1.45),
            ),
          ),
        ],
      ),
    );
  }

  Widget _barBawah() {
    final nonaktif = _expired || (_metodeIdx == 0 && !_saldoCukup);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(top: BorderSide(color: _garis)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'TOTAL PEMBAYARAN',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: _teksKedua,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                _rupiah(_total),
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: _teksUtama,
                ),
              ),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: SizedBox(
              height: 54,
              child: ElevatedButton(
                onPressed: _busy ? null : _bayar,
                style: ElevatedButton.styleFrom(
                  backgroundColor: nonaktif ? const Color(0xFFB8B8E0) : _biru,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: _busy
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Flexible(
                            child: Text(
                              'Bayar Sekarang',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          SizedBox(width: 8),
                          Icon(Icons.arrow_forward_rounded, size: 20),
                        ],
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
