import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../../application/services/auth_session.dart';
import '../../application/services/membership_service.dart';
import 'extension_sukses_page.dart';
import 'meja_foto.dart'; 

// ============================================================
// PERPANJANGAN WAKTU BERMAIN
// API: /reservasi, /meja, /membership, /perpanjangan, /pembayaran
// ============================================================

class _Opsi {
  final String judul;
  final int menit;
  final String tag;
  final double potongan; // bundel, contoh 0.15 = 15%
  const _Opsi(this.judul, this.menit, this.tag, this.potongan);
}

class _Tambahan {
  final String judul;
  final String ket;
  final int harga;
  const _Tambahan(this.judul, this.ket, this.harga);
}

class _Metode {
  final String nama;
  final String simpan; // maksimal 11 karakter (kolom metode_bayar)
  final IconData ikon;
  const _Metode(this.nama, this.simpan, this.ikon);
}

class ExtensionPage extends StatefulWidget {
  /// Reservasi yang diperpanjang. Kalau null, dipilih booking aktif milik user.
  final int? reservasiId;
  final Object? notifier;
  final Object? booking;
  final VoidCallback? onBack;

  const ExtensionPage({
    super.key,
    this.reservasiId,
    this.notifier,
    this.booking,
    this.onBack,
  });

  @override
  State<ExtensionPage> createState() => _ExtensionPageState();
}

class _ExtensionPageState extends State<ExtensionPage> {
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
  static const Color _bg = Color(0xFFF8F8FD);
  static const Color _biru = Color(0xFF0A14E6);
  static const Color _biruMuda = Color(0xFFE7EAFA);
  static const Color _teksUtama = Color(0xFF14142B);
  static const Color _teksKedua = Color(0xFF5D6475);
  static const Color _garis = Color(0xFFE9E7F5);
  static const Color _merah = Color(0xFFDC2626);
  static const Color _merahMuda = Color(0xFFFEE2E2);

  static const List<_Opsi> _opsiList = [
    _Opsi('+30 Menit', 30, 'Reguler', 0),
    _Opsi('+1 Jam Penuh', 60, 'Best Value', 0),
    _Opsi('+2 Jam', 120, 'Ekstra Santai', 0.15),
  ];

  static const List<_Tambahan> _tambahanList = [
    _Tambahan('Pitcher Lemon Tea & Snack Platter',
        'Free refill es batu & kacang oven', 30000),
    _Tambahan('Kaos Tangan Pro Cueist (3-Jari)',
        'Bahan breathable elastis microfiber', 10000),
  ];

  static const List<_Metode> _metodeList = [
    _Metode('Billiardz Pay', 'Saldo', Icons.account_balance_wallet_rounded),
    _Metode('QRIS', 'QRIS', Icons.qr_code_2_rounded),
    _Metode('Debit Card', 'Debit', Icons.credit_card_rounded),
  ];

  // Data
  bool _loading = true;
  String? _error;
  bool _busy = false;

  Map<String, dynamic>? _reservasi;
  Map<String, dynamic>? _meja;
  List<Map<String, dynamic>> _lain = []; // reservasi lain di meja yang sama
  int _diskonMember = 0;
  String _levelMember = '';

  late DateTime _mulai;
  late DateTime _selesai;

  // Pilihan
  int _opsiIdx = 1;
  final Set<int> _tambahanDipilih = {0};
  int _metodeIdx = 0;

  Timer? _timer;
  DateTime _sekarang = DateTime.now();

  @override
  void initState() {
    super.initState();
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

  String _dua(int n) => n.toString().padLeft(2, '0');

  DateTime? _waktuMulai(Map<String, dynamic> r) {
    final t = '${r['tanggal_main'] ?? ''}';
    if (t.length < 10) return null;
    final tgl = DateTime.tryParse(t.substring(0, 10));
    if (tgl == null) return null;
    final bag = '${r['jam_mulai'] ?? '00:00'}'.split(':');
    final jam = int.tryParse(bag.first) ?? 0;
    final menit = bag.length > 1 ? (int.tryParse(bag[1]) ?? 0) : 0;
    return DateTime(tgl.year, tgl.month, tgl.day, jam, menit);
  }

  DateTime? _waktuSelesai(Map<String, dynamic> r) {
    final m = _waktuMulai(r);
    if (m == null) return null;
    final d = int.tryParse('${r['durasi_jam']}') ?? 1;
    return m.add(Duration(hours: d));
  }

  bool _batal(Map<String, dynamic> r) {
    final s = '${r['status'] ?? ''}'.toLowerCase();
    return s.contains('batal') || s.contains('cancel');
  }

  Future<void> _muat() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final resR = await _dio.get('/reservasi');
      final semua = _daftar(resR.data);

      final uid = AuthSession.userId;
      var milik = semua.where((r) => !_batal(r)).toList();
      if (uid != null) {
        milik = milik.where((r) => '${r['user_id']}' == '$uid').toList();
      }

      Map<String, dynamic>? pilih;
      if (widget.reservasiId != null) {
        for (final r in semua) {
          if ('${r['id']}' == '${widget.reservasiId}') {
            pilih = r;
            break;
          }
        }
      }

      if (pilih == null) {
        final sekarang = DateTime.now();
        // 1. sesi yang sedang berjalan
        for (final r in milik) {
          final m = _waktuMulai(r);
          final s = _waktuSelesai(r);
          if (m != null && s != null && !sekarang.isBefore(m) && sekarang.isBefore(s)) {
            pilih = r;
            break;
          }
        }
        // 2. sesi terdekat yang belum mulai
        if (pilih == null) {
          Map<String, dynamic>? terdekat;
          DateTime? waktuTerdekat;
          for (final r in milik) {
            final m = _waktuMulai(r);
            if (m != null && m.isAfter(sekarang)) {
              if (waktuTerdekat == null || m.isBefore(waktuTerdekat)) {
                terdekat = r;
                waktuTerdekat = m;
              }
            }
          }
          pilih = terdekat;
        }
        // 3. reservasi terakhir
        if (pilih == null && milik.isNotEmpty) {
          milik.sort((a, b) {
            final x = _waktuMulai(a) ?? DateTime(2000);
            final y = _waktuMulai(b) ?? DateTime(2000);
            return y.compareTo(x);
          });
          pilih = milik.first;
        }
      }

      if (pilih == null) {
        if (!mounted) return;
        setState(() {
          _reservasi = null;
          _loading = false;
        });
        return;
      }

      final mulai = _waktuMulai(pilih);
      final selesai = _waktuSelesai(pilih);
      if (mulai == null || selesai == null) {
        throw Exception('Data jadwal reservasi tidak valid');
      }

      // Meja
      Map<String, dynamic>? meja;
      try {
        final resM = await _dio.get('/meja');
        for (final m in _daftar(resM.data)) {
          if ('${m['id']}' == '${pilih['meja_id']}') {
            meja = m;
            break;
          }
        }
      } on DioException {
        meja = null;
      }

      // Reservasi lain di meja yang sama
      final lain = semua
          .where((r) =>
              !_batal(r) &&
              '${r['id']}' != '${pilih!['id']}' &&
              '${r['meja_id']}' == '${pilih['meja_id']}')
          .toList();

      // Diskon member
      int diskon = 0;
      String level = '';
      if (uid != null) {
        try {
          final mem = await MembershipService().getMembership(uid);
          if (mem != null) {
            diskon = mem.diskonPersen;
            level = mem.level;
          }
        } catch (_) {}
      }

      if (!mounted) return;
      setState(() {
        _reservasi = pilih;
        _meja = meja;
        _lain = lain;
        _mulai = mulai;
        _selesai = selesai;
        _diskonMember = diskon;
        _levelMember = level;
        _loading = false;
        _pastikanOpsiValid();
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
        _error = '$e'.replaceFirst('Exception: ', '');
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

  // ------------------------------------------------------------
  // LOGIKA
  // ------------------------------------------------------------
  int get _hargaPerJam => int.tryParse('${_meja?['harga_per_jam']}') ?? 0;

  /// Apakah rentang tambahan bentrok dengan booking lain di meja yang sama.
  bool _bentrok(int menit) {
    final akhirBaru = _selesai.add(Duration(minutes: menit));
    for (final r in _lain) {
      final m = _waktuMulai(r);
      final s = _waktuSelesai(r);
      if (m == null || s == null) continue;
      if (m.isBefore(akhirBaru) && s.isAfter(_selesai)) return true;
    }
    return false;
  }

  DateTime? get _bookingBerikutnya {
    DateTime? hasil;
    for (final r in _lain) {
      final m = _waktuMulai(r);
      if (m == null || m.isBefore(_selesai)) continue;
      if (hasil == null || m.isBefore(hasil)) hasil = m;
    }
    return hasil;
  }

  bool get _sesiBerakhir => !_sekarang.isBefore(_selesai);

  void _pastikanOpsiValid() {
    if (!_bentrok(_opsiList[_opsiIdx].menit)) return;
    for (int i = 0; i < _opsiList.length; i++) {
      if (!_bentrok(_opsiList[i].menit)) {
        _opsiIdx = i;
        return;
      }
    }
  }

  int _hargaAsli(_Opsi o) => (_hargaPerJam * o.menit / 60).round();

  int _hargaBundel(_Opsi o) =>
      (_hargaAsli(o) * (1 - o.potongan)).round();

  int _hargaSetelahMember(_Opsi o) =>
      (_hargaBundel(o) * (100 - _diskonMember) / 100).round();

  int get _biayaLounge {
    int t = 0;
    for (final i in _tambahanDipilih) {
      t += _tambahanList[i].harga;
    }
    return t;
  }

  int get _total =>
      _hargaSetelahMember(_opsiList[_opsiIdx]) + _biayaLounge;

  int get _hematMember =>
      _hargaBundel(_opsiList[_opsiIdx]) -
      _hargaSetelahMember(_opsiList[_opsiIdx]);

  DateTime get _selesaiBaru =>
      _selesai.add(Duration(minutes: _opsiList[_opsiIdx].menit));

  String _jam(DateTime d) => '${_dua(d.hour)}:${_dua(d.minute)}';

  String _rupiah(int v) {
    final s = v.toString();
    final b = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
      b.write(s[i]);
    }
    return 'Rp $b';
  }

  String _hitungMundur() {
    final target = _sekarang.isBefore(_mulai) ? _mulai : _selesai;
    var d = target.difference(_sekarang);
    if (d.isNegative) d = Duration.zero;
    final h = d.inHours;
    final m = d.inMinutes.remainder(60);
    final s = d.inSeconds.remainder(60);
    return '${_dua(h)}:${_dua(m)}:${_dua(s)}';
  }

  double _progress() {
    final total = _selesai.difference(_mulai).inSeconds;
    if (total <= 0) return 1;
    final lewat = _sekarang.difference(_mulai).inSeconds;
    return (lewat / total).clamp(0.0, 1.0);
  }

  String _chipSisa() {
    if (_sekarang.isBefore(_mulai)) return 'Belum Mulai';
    final menit = _selesai.difference(_sekarang).inMinutes;
    if (menit <= 0) return 'Berakhir';
    return '$menit Menit Tersisa';
  }

  void _toast(String pesan) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(pesan), behavior: SnackBarBehavior.floating),
    );
  }

  void _kembali() {
    if (widget.onBack != null) {
      widget.onBack!();
    } else if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  // ------------------------------------------------------------
  // BAYAR & PERPANJANG
  // ------------------------------------------------------------
  Future<void> _bayar() async {
    final r = _reservasi;
    if (r == null || _busy) return;

    if (_sesiBerakhir) {
      _toast('Sesi sudah berakhir, perpanjangan tidak bisa dilakukan.');
      return;
    }
    final opsi = _opsiList[_opsiIdx];
    if (_bentrok(opsi.menit)) {
      _toast('Meja sudah dipesan pada waktu tersebut. Pilih durasi lain.');
      return;
    }

    setState(() => _busy = true);

    final id = int.parse('${r['id']}');
    final total = _total;
    final metode = _metodeList[_metodeIdx].simpan;
    final tambahJam = opsi.menit ~/ 60; // 30 menit tercatat 0 jam utuh
    final hariIni = DateTime.now();
    final tglBayar =
        '${hariIni.year}-${_dua(hariIni.month)}-${_dua(hariIni.day)}';

    try {
      // 1. Catat perpanjangan
      await _dio.post('/perpanjangan', data: {
        'booking_id': id,
        'tambahan_jam': tambahJam,
        'biaya_tambahan': total,
        'jam_selesai_baru': _jam(_selesaiBaru),
        'tanggal_perpanjangan': tglBayar,
        'status': 'berhasil',
      });

      // 2. Catat pembayaran
      try {
        await _dio.post('/pembayaran', data: {
          'reservasi_id': id,
          'metode_bayar': metode,
          'jumlah_bayar': total,
          'tanggal_bayar': tglBayar,
          'status_bayar': 'lunas',
        });
      } on DioException catch (e) {
        _toast('Perpanjangan tersimpan, pembayaran gagal dicatat: ${_pesan(e)}');
      }

      // 3. Perbarui reservasi (durasi dan total)
      final durasiLama = int.tryParse('${r['durasi_jam']}') ?? 1;
      final totalLama = int.tryParse('${r['total_harga']}') ?? 0;
      try {
        await _dio.put('/reservasi/$id', data: {
          'user_id': r['user_id'],
          'meja_id': r['meja_id'],
          'tanggal_main': '${r['tanggal_main']}'.substring(0, 10),
          'jam_mulai': r['jam_mulai'],
          'durasi_jam': durasiLama + tambahJam,
          'total_harga': totalLama + total,
          'status': r['status'],
        });
      } on DioException catch (e) {
        _toast('Reservasi gagal diperbarui: ${_pesan(e)}');
      }

      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => ExtensionSuksesPage(
            additionalHours: tambahJam < 1 ? 1 : tambahJam,
          ),
        ),
      );
    } on DioException catch (e) {
      _toast('Gagal memperpanjang: ${_pesan(e)}');
    } catch (e) {
      _toast('Gagal memperpanjang: $e');
    }

    if (mounted) setState(() => _busy = false);
  }

  void _pilihMetode() {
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
              const Text('Pilih Metode Pembayaran',
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: _teksUtama)),
              const SizedBox(height: 8),
              for (int i = 0; i < _metodeList.length; i++)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(_metodeList[i].ikon, color: _biru),
                  title: Text(_metodeList[i].nama,
                      style: const TextStyle(
                          color: _teksUtama, fontWeight: FontWeight.w700)),
                  trailing: i == _metodeIdx
                      ? const Icon(Icons.check_circle, color: _biru)
                      : null,
                  onTap: () {
                    setState(() => _metodeIdx = i);
                    Navigator.pop(ctx);
                  },
                ),
            ],
          ),
        ),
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
      bottomNavigationBar:
          (!_loading && _error == null && _reservasi != null) ? _barBawah() : null,
    );
  }

  Widget _appBar() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          IconButton(
            onPressed: _kembali,
            icon: const Icon(Icons.close_rounded, color: _teksUtama, size: 26),
          ),
          const Expanded(
            child: Text('Perpanjangan Waktu Bermain',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: _teksUtama)),
          ),
          Container(
            width: 38,
            height: 38,
            decoration:
                const BoxDecoration(color: _biru, shape: BoxShape.circle),
            child: const Icon(Icons.person_rounded,
                color: Colors.white, size: 20),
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
            ],
          ),
        ),
      );
    }
    if (_reservasi == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.event_busy_outlined,
                  size: 52, color: _teksKedua),
              const SizedBox(height: 10),
              const Text('Belum ada sesi untuk diperpanjang',
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: _teksUtama)),
              const SizedBox(height: 6),
              const Text('Buat booking dulu, lalu kembali ke halaman ini.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: _teksKedua)),
              const SizedBox(height: 14),
              ElevatedButton(
                onPressed: _kembali,
                style: ElevatedButton.styleFrom(
                    backgroundColor: _biru, foregroundColor: Colors.white),
                child: const Text('Kembali'),
              ),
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
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
        children: [
          _kartuSesi(),
          const SizedBox(height: 14),
          _kartuKetersediaan(),
          const SizedBox(height: 20),
          _judulSeksi('Pilih Tambahan Durasi',
              trailing: _diskonMember > 0
                  ? '${_levelMember.isEmpty ? 'Member' : '$_levelMember Member'} -$_diskonMember%'
                  : null),
          const SizedBox(height: 10),
          for (int i = 0; i < _opsiList.length; i++) _kartuOpsi(i),
          const SizedBox(height: 14),
          _judulSeksi('Lounge & Refill Tambahan'),
          const SizedBox(height: 10),
          for (int i = 0; i < _tambahanList.length; i++) _kartuTambahan(i),
          const SizedBox(height: 14),
          _judulSeksi('Metode Pembayaran Cepat'),
          const SizedBox(height: 10),
          _kartuMetode(),
          const SizedBox(height: 18),
          _kartuRincian(),
          const SizedBox(height: 14),
          _infoLampu(),
          const SizedBox(height: 14),
          Center(
            child: TextButton(
              onPressed: _kembali,
              child: const Text('Kembali ke Sesi Aktif',
                  style: TextStyle(
                      color: _teksUtama,
                      fontSize: 14,
                      fontWeight: FontWeight.w700)),
            ),
          ),
        ],
      ),
    );
  }

  BoxDecoration _dekor({bool pilih = false}) {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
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

  Widget _judulSeksi(String teks, {String? trailing}) {
    return Row(
      children: [
        Expanded(
          child: Text(teks,
              style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: _teksUtama)),
        ),
        if (trailing != null) ...[
          const Icon(Icons.workspace_premium_rounded,
              size: 14, color: _biru),
          const SizedBox(width: 4),
          Text(trailing,
              style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: _biru)),
        ],
      ],
    );
  }

  // ---------- Kartu sesi ----------
  Widget _kartuSesi() {
    final r = _reservasi!;
    final noMeja = '${_meja?['no_meja'] ?? r['meja_id']}'.trim();
    final tipe = '${_meja?['tipe_meja'] ?? '-'}';
    final namaMeja =
        noMeja.toLowerCase().contains('meja') ? noMeja : 'Meja $noMeja';
    final belumMulai = _sekarang.isBefore(_mulai);
    final berakhir = _sesiBerakhir;
    final kode = 'BK-${_dua(_mulai.year % 100)}${_dua(_mulai.month)}-${'${r['id']}'.padLeft(4, '0')}';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _dekor(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        _chip(tipe.toUpperCase(), _biruMuda, _biru),
                        _chip(kode, _biruMuda, _teksKedua),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text('$namaMeja • $tipe',
                        style: const TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w900,
                            color: _teksUtama)),
                    const SizedBox(height: 4),
                    const Row(
                      children: [
                        Icon(Icons.location_on_outlined,
                            size: 14, color: _biru),
                        SizedBox(width: 4),
                        Flexible(
                          child: Text('Billiardz Arena Senayan Lt. 3',
                              style: TextStyle(
                                  fontSize: 12, color: _teksKedua)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
                     Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  // ... tidak diubah ...
                ),
              ),
              fotoMejaKartu(
                '$tipe $namaMeja',
                id: int.tryParse('${r['meja_id']}') ?? 0,
                width: 72,
                height: 72,
                radius: 14,
              ),
            ],
          ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F1FA),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.circle,
                        size: 10, color: berakhir ? _teksKedua : _merah),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        belumMulai ? 'MULAI DALAM' : 'SISA WAKTU BERMAIN',
                        style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: berakhir ? _teksKedua : _merah),
                      ),
                    ),
                    _chip(_chipSisa(), _merahMuda, _merah),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(_hitungMundur(),
                        style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w900,
                            color: _teksUtama)),
                    const Spacer(),
                    Flexible(
                      child: Text(
                        'Jadwal: ${_jam(_mulai)} - ${_jam(_selesai)} WIB',
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                            fontSize: 11.5, color: _teksKedua),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: _progress(),
                    minHeight: 8,
                    backgroundColor: const Color(0xFFE2E0F2),
                    valueColor: const AlwaysStoppedAnimation(_biru),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(String teks, Color latar, Color warna) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: latar,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(teks,
          style: TextStyle(
              fontSize: 10.5, fontWeight: FontWeight.w800, color: warna)),
    );
  }

  // ---------- Ketersediaan ----------
  Widget _kartuKetersediaan() {
    final berikut = _bookingBerikutnya;
    final adaBentrok = _bentrok(_opsiList.first.menit);
    final berakhir = _sesiBerakhir;

    String judul;
    String ket;
    String chip;
    IconData ikon = Icons.verified_outlined;
    Color warna = _biru;

    if (berakhir) {
      judul = 'Sesi sudah berakhir';
      ket = 'Perpanjangan hanya untuk sesi yang masih berjalan.';
      chip = 'Berakhir';
      ikon = Icons.timer_off_outlined;
      warna = _teksKedua;
    } else if (adaBentrok) {
      judul = 'Meja tidak bisa diperpanjang';
      ket = berikut == null
          ? 'Ada booking lain tepat setelah sesi kamu.'
          : 'Booking berikutnya mulai ${_jam(berikut)} WIB.';
      chip = 'Terisi';
      ikon = Icons.block_rounded;
      warna = _merah;
    } else {
      judul = 'Meja Tersedia untuk Diperpanjang!';
      ket = berikut == null
          ? 'Tidak ada booking berikutnya hari ini.'
          : 'Tidak ada booking berikutnya s/d ${_jam(berikut)} WIB';
      chip = 'Kondisi Prima';
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: _dekor(),
      child: Row(
        children: [
          Icon(ikon, color: warna, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(judul,
                    style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: _teksUtama)),
                const SizedBox(height: 2),
                Text(ket,
                    style:
                        const TextStyle(fontSize: 12, color: _teksKedua)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _chip(chip, _biruMuda, warna),
        ],
      ),
    );
  }

  // ---------- Opsi durasi ----------
  Widget _kartuOpsi(int i) {
    final o = _opsiList[i];
    final dipilih = _opsiIdx == i;
    final bentrok = _bentrok(o.menit);
    final akhir = _selesai.add(Duration(minutes: o.menit));
    final asli = _hargaAsli(o);
    final akhirHarga = _hargaSetelahMember(o);
    final adaCoret = akhirHarga < asli;
    final populer = i == 1;

    return GestureDetector(
      onTap: bentrok ? null : () => setState(() => _opsiIdx = i),
      child: Opacity(
        opacity: bentrok ? 0.45 : 1,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.fromLTRB(14, 16, 14, 16),
              decoration: _dekor(pilih: dipilih),
              child: Row(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: dipilih ? _biru : _biruMuda,
                      shape: BoxShape.circle,
                    ),
                    child: dipilih
                        ? const Icon(Icons.check_rounded,
                            size: 16, color: Colors.white)
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(o.judul,
                                  style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w900,
                                      color: _teksUtama)),
                            ),
                            if (i == 2) ...[
                              const SizedBox(width: 8),
                              _chip('MIDNIGHT', _biruMuda, _biru),
                            ],
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          bentrok
                              ? 'Bentrok dengan booking lain'
                              : 'Sesi hingga ${_jam(akhir)} WIB • ${o.tag}',
                          style: TextStyle(
                              fontSize: 11.5,
                              color: bentrok ? _merah : _teksKedua),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      if (adaCoret)
                        Text(_rupiah(asli),
                            style: const TextStyle(
                                fontSize: 11,
                                color: _teksKedua,
                                decoration: TextDecoration.lineThrough)),
                      Text(_rupiah(akhirHarga),
                          style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w900,
                              color: dipilih ? _biru : _teksUtama)),
                    ],
                  ),
                ],
              ),
            ),
            if (populer && !bentrok)
              Positioned(
                top: -8,
                right: 0,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: const BoxDecoration(
                    color: _biru,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(10),
                      bottomLeft: Radius.circular(10),
                      topRight: Radius.circular(10),
                    ),
                  ),
                  child: const Text('PALING POPULER',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.4)),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ---------- Tambahan lounge ----------
  Widget _kartuTambahan(int i) {
    final t = _tambahanList[i];
    final dipilih = _tambahanDipilih.contains(i);
    return GestureDetector(
      onTap: () => setState(() {
        if (dipilih) {
          _tambahanDipilih.remove(i);
        } else {
          _tambahanDipilih.add(i);
        }
      }),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: _dekor(pilih: dipilih),
        child: Row(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: dipilih ? _biru : _biruMuda,
                borderRadius: BorderRadius.circular(6),
              ),
              child: dipilih
                  ? const Icon(Icons.check_rounded,
                      size: 16, color: Colors.white)
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(t.judul,
                      style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: _teksUtama)),
                  const SizedBox(height: 2),
                  Text(t.ket,
                      style:
                          const TextStyle(fontSize: 11, color: _teksKedua)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text('+${_rupiah(t.harga)}',
                style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: _biru)),
          ],
        ),
      ),
    );
  }

  // ---------- Metode ----------
  Widget _kartuMetode() {
    final m = _metodeList[_metodeIdx];
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: _dekor(),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F1FA),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: _biru,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(m.ikon, color: Colors.white, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(m.nama,
                                style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: _teksUtama)),
                          ),
                          if (_metodeIdx == 0) ...[
                            const SizedBox(width: 6),
                            _chip('1-Tap', Colors.white, _teksKedua),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      const Text('Pembayaran langsung dari aplikasi',
                          style:
                              TextStyle(fontSize: 11.5, color: _teksKedua)),
                    ],
                  ),
                ),
                const Icon(Icons.radio_button_checked_rounded,
                    color: _biru, size: 24),
              ],
            ),
          ),
          const SizedBox(height: 10),
          GestureDetector(
            onTap: _pilihMetode,
            child: const Row(
              children: [
                Icon(Icons.swap_horiz_rounded, size: 18, color: _teksKedua),
                SizedBox(width: 6),
                Expanded(
                  child: Text('Ganti metode pembayaran',
                      style: TextStyle(fontSize: 12.5, color: _teksKedua)),
                ),
                Icon(Icons.chevron_right_rounded, color: _teksKedua),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------- Rincian ----------
  Widget _kartuRincian() {
    final o = _opsiList[_opsiIdx];
    final labelDurasi = o.menit >= 60
        ? '+${o.menit ~/ 60} Jam'
        : '+${o.menit} Menit';

    Widget baris(String kiri, String kanan,
        {Color warna = _teksUtama, bool biru = false}) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          children: [
            Expanded(
              child: Text(kiri,
                  style: TextStyle(
                      fontSize: 13.5, color: biru ? _biru : _teksKedua)),
            ),
            Text(kanan,
                style: TextStyle(
                    fontSize: 13.5,
                    color: warna,
                    fontWeight: biru ? FontWeight.w700 : FontWeight.w500)),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _dekor(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Expanded(
                child: Text('Rincian Perpanjangan',
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: _teksUtama)),
              ),
              const SizedBox(width: 8),
              _chip('Sesi Baru: ${_jam(_mulai)} - ${_jam(_selesaiBaru)}',
                  _biruMuda, _teksKedua),
            ],
          ),
          const SizedBox(height: 10),
          baris('Biaya Tambahan Meja ($labelDurasi)',
              _rupiah(_hargaBundel(o))),
          baris('Lounge Refill & F&B', _rupiah(_biayaLounge)),
          if (_diskonMember > 0)
            baris(
              'Benefit Diskon ${_levelMember.isEmpty ? 'Member' : '$_levelMember Member'}',
              '-${_rupiah(_hematMember)}',
              biru: true,
              warna: _biru,
            ),
          const Divider(height: 22, color: _garis),
          Row(
            children: [
              const Expanded(
                child: Text('Total Pembayaran',
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: _teksUtama)),
              ),
              Text(_rupiah(_total),
                  style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: _biru)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _infoLampu() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F1FA),
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.lightbulb_outline_rounded, size: 18, color: _biru),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Lampu meja dan timer digital arena diperpanjang otomatis seketika setelah pembayaran terkonfirmasi tanpa jeda permainan.',
              style: TextStyle(fontSize: 12, color: _teksKedua, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }

  // ---------- Bar bawah ----------
  Widget _barBawah() {
    final nonaktif = _sesiBerakhir || _bentrok(_opsiList[_opsiIdx].menit);
    return SafeArea(
      top: false,
      child: Container(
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
                const Text('TOTAL EKSTENSI',
                    style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: _teksKedua)),
                const SizedBox(height: 2),
                Text(_rupiah(_total),
                    style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w900,
                        color: _biru)),
              ],
            ),
            const SizedBox(width: 14),
            Expanded(
              child: SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: (_busy || nonaktif) ? null : _bayar,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _biru,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: const Color(0xFFB8B8E0),
                    disabledForegroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  child: _busy
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white),
                        )
                      : const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Flexible(
                              child: Text('Bayar & Perpanjang',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w800)),
                            ),
                            SizedBox(width: 6),
                            Icon(Icons.arrow_forward_rounded, size: 18),
                          ],
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}