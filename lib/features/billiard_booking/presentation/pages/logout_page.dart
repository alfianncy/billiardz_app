import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../../application/services/auth_session.dart';
import '../../application/services/membership_service.dart';
import '../../application/services/wallet_store.dart';
import 'login_page.dart';

class LogoutPage extends StatefulWidget {
  const LogoutPage({super.key});

  @override
  State<LogoutPage> createState() => _LogoutPageState();
}

class _LogoutPageState extends State<LogoutPage> {
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: 'https://apilearn.kaylabs.id/api/v1/p-10lb7nap',
      connectTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 20),
      headers: {'Accept': 'application/json'},
    ),
  );

  static const Color _bg = Color(0xFFF8F6FF);
  static const Color _biru = Color(0xFF0000C8);
  static const Color _biruMuda = Color(0xFFE7EAFA);
  static const Color _tonal = Color(0xFFEFEDFB);
  static const Color _teksUtama = Color(0xFF14142B);
  static const Color _teksKedua = Color(0xFF5D6475);
  static const Color _garis = Color(0xFFE9E7F5);
  static const Color _merahTua = Color(0xFF9B0000);
  static const Color _merahMuda = Color(0xFFFFDAD3);

  MembershipData? _member;
  String _sesiMeja = 'Tidak ada sesi aktif';
  String _sesiJam = '-';
  bool _adaSesi = false;

  @override
  void initState() {
    super.initState();
    _muat();
  }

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

  Future<void> _muat() async {
    final uid = AuthSession.userId;
    if (uid == null) return;

    MembershipData? member;
    try {
      member = await MembershipService().getMembership(uid);
    } catch (_) {}

    String sesiMeja = 'Tidak ada sesi aktif';
    String sesiJam = '-';
    bool adaSesi = false;

    try {
      final hasil = await Future.wait([
        _dio.get('/reservasi'),
        _dio.get('/meja'),
      ]);
      final reservasi = _daftar(hasil[0].data);
      final meja = _daftar(hasil[1].data);
      final sekarang = DateTime.now();

      for (final r in reservasi) {
        if ('${r['user_id']}' != '$uid') continue;
        final s = '${r['status']}'.toLowerCase();
        if (s.contains('batal') || s.contains('cancel')) continue;

        final t = '${r['tanggal_main']}';
        if (t.length < 10) continue;
        final tgl = DateTime.tryParse(t.substring(0, 10));
        if (tgl == null) continue;
        final bag = '${r['jam_mulai']}'.split(':');
        final jam = int.tryParse(bag.first) ?? 0;
        final menit = bag.length > 1 ? (int.tryParse(bag[1]) ?? 0) : 0;
        final mulai = DateTime(tgl.year, tgl.month, tgl.day, jam, menit);
        final selesai = mulai
            .add(Duration(hours: int.tryParse('${r['durasi_jam']}') ?? 1));

        if (!sekarang.isBefore(mulai) && sekarang.isBefore(selesai)) {
          String nama = 'Meja ${r['meja_id']}';
          String tipe = '';
          for (final m in meja) {
            if ('${m['id']}' == '${r['meja_id']}') {
              final no = '${m['no_meja'] ?? ''}'.trim();
              if (no.isNotEmpty) {
                nama = no.toLowerCase().contains('meja') ? no : 'Meja $no';
              }
              tipe = '${m['tipe_meja'] ?? ''}';
              break;
            }
          }
          sesiMeja = tipe.isEmpty ? nama : '$nama $tipe';
          sesiJam = 'Selesai ${_dua(selesai.hour)}:${_dua(selesai.minute)} WIB';
          adaSesi = true;
          break;
        }
      }
    } catch (_) {}

    if (!mounted) return;
    setState(() {
      _member = member;
      _sesiMeja = sesiMeja;
      _sesiJam = sesiJam;
      _adaSesi = adaSesi;
    });
  }

  String _angka(int v) {
    final s = v.toString();
    final b = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
      b.write(s[i]);
    }
    return b.toString();
  }

  String get _nama {
    final n = (AuthSession.nama ?? '').trim();
    return n.isEmpty ? 'Pengguna Billiardz' : n;
  }

  String get _email {
    final e = (AuthSession.email ?? '').trim();
    return e.isEmpty ? '-' : e;
  }

  String get _tier {
    final l = _member?.level ?? '';
    return l.isEmpty ? 'MEMBER' : '${l.toUpperCase()} TIER';
  }

  String get _inisial {
    final n = _nama.trim();
    return n.isEmpty ? '?' : n[0].toUpperCase();
  }

  // ------------------------------------------------------------
  // AKSI
  // ------------------------------------------------------------
  void _batal() {
    if (Navigator.of(context).canPop()) Navigator.of(context).pop();
  }

  void _keluar() {
    AuthSession.clear();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  void _support() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hubungi Support'),
        content: const Text(
          'Butuh bantuan akun atau ganti PIN?\n\nHubungi Floor Manager di Billiardz Senayan Lt. 3 atau lewat WhatsApp arena.',
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Tutup')),
        ],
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
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                child: Column(
                  children: [
                    _kartuUtama(),
                    const SizedBox(height: 22),
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.circle, size: 5, color: Color(0xFFB8B8E0)),
                        SizedBox(width: 8),
                        Text('BILLIARDZ CLUB SECURITY',
                            style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.8,
                                color: Color(0xFFA0A0BC))),
                        SizedBox(width: 8),
                        Icon(Icons.circle, size: 5, color: Color(0xFFB8B8E0)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _appBar() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      child: Row(
        children: [
          IconButton(
            onPressed: _batal,
            icon: const Icon(Icons.arrow_back_rounded,
                color: _teksUtama, size: 24),
          ),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: const BoxDecoration(
                      color: _biru, shape: BoxShape.circle),
                  child: const Icon(Icons.flag_rounded,
                      color: Colors.white, size: 18),
                ),
                const SizedBox(width: 8),
                const Flexible(
                  child: Text('KONFIRMASI LOG OUT',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: _teksUtama)),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: _batal,
            icon: const Icon(Icons.close_rounded,
                color: _teksKedua, size: 24),
          ),
        ],
      ),
    );
  }

  Widget _kartuUtama() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 22, 16, 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: _biru.withValues(alpha: 0.08),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          _ikonKeluar(),
          const SizedBox(height: 18),
          const Text('Yakin Ingin Keluar?',
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 27,
                  fontWeight: FontWeight.w900,
                  color: _teksUtama)),
          const SizedBox(height: 10),
          Text.rich(
            TextSpan(
              style: const TextStyle(
                  fontSize: 14, color: _teksKedua, height: 1.5),
              children: [
                const TextSpan(text: 'Kamu akan keluar dari akun '),
                TextSpan(
                    text: _nama,
                    style: const TextStyle(
                        fontWeight: FontWeight.w800, color: _teksUtama)),
                const TextSpan(
                    text:
                        ' di perangkat ini. Sesi reservasi dan saldo kamu tetap tersimpan aman.'),
              ],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 18),
          _kartuAkun(),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton.icon(
              onPressed: _keluar,
              style: ElevatedButton.styleFrom(
                backgroundColor: _merahTua,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              icon: const Icon(Icons.power_settings_new_rounded, size: 22),
              label: const Text('Ya, Keluar Akun',
                  style:
                      TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              onPressed: _batal,
              style: ElevatedButton.styleFrom(
                backgroundColor: _tonal,
                foregroundColor: _teksUtama,
                elevation: 0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              icon: const Icon(Icons.arrow_back_rounded, size: 20),
              label: const Text('Batal, Tetap di Akun',
                  style:
                      TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
            ),
          ),
          const SizedBox(height: 18),
          GestureDetector(
            onTap: _support,
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.help_outline_rounded,
                    size: 16, color: _teksKedua),
                SizedBox(width: 10),
                Flexible(
                  child: Text.rich(
                    TextSpan(
                      style: TextStyle(fontSize: 12.5, color: _teksKedua),
                      children: [
                        TextSpan(text: 'Butuh bantuan akun atau ganti PIN? '),
                        TextSpan(
                            text: 'Hubungi Support',
                            style: TextStyle(
                                fontWeight: FontWeight.w800, color: _biru)),
                      ],
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _ikonKeluar() {
    return SizedBox(
      width: 100,
      height: 100,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 90,
            height: 90,
            decoration: const BoxDecoration(
                color: _merahMuda, shape: BoxShape.circle),
            child: const Icon(Icons.logout_rounded,
                size: 40, color: _merahTua),
          ),
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: _biru,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: const Icon(Icons.manage_history_rounded,
                  size: 16, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _kartuAkun() {
    final poin = _member?.poin ?? 0;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _tonal,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: const BoxDecoration(
                    color: Color(0xFFD0D0D8), shape: BoxShape.circle),
                alignment: Alignment.center,
                child: Text(_inisial,
                    style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: _teksUtama)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_nama,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: _teksUtama)),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: _biru,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(_tier,
                          style: const TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              color: Colors.white)),
                    ),
                    const SizedBox(height: 4),
                    Text(_email,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 12, color: _teksKedua)),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('${_angka(poin)} Pts',
                      style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: _biru)),
                  const SizedBox(height: 2),
                  const Text('Klub Billiardz',
                      style: TextStyle(fontSize: 10, color: _teksKedua)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _kotakInfo(
                  'BILLIARDZ PAY',
                  'Rp ${_angka(WalletStore.saldo)}',
                  Icons.shield_outlined,
                  'Saldo Terlindungi',
                  const Icon(Icons.circle, size: 8, color: _biru),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _kotakInfo(
                  'SESI MEJA',
                  _sesiMeja,
                  Icons.schedule_rounded,
                  _sesiJam,
                  _adaSesi
                      ? const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.circle,
                                size: 7, color: Color(0xFF8E8EF0)),
                            SizedBox(width: 3),
                            Text('LIVE',
                                style: TextStyle(
                                    fontSize: 9,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF8E8EF0))),
                          ],
                        )
                      : const SizedBox.shrink(),
                  kecil: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _biruMuda.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: _garis),
            ),
            child: const Row(
              children: [
                Icon(Icons.cloud_done_outlined, size: 18, color: _biru),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Data riwayat pertandingan dan invoice booking telah tersinkronisasi.',
                    style: TextStyle(fontSize: 12, color: _teksKedua),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _kotakInfo(String label, String nilai, IconData ikon, String sub,
      Widget penanda,
      {bool kecil = false}) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(label,
                    style: const TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.4,
                        color: _teksKedua)),
              ),
              penanda,
            ],
          ),
          const SizedBox(height: 8),
          Text(nilai,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                  fontSize: kecil ? 14.5 : 18,
                  fontWeight: FontWeight.w800,
                  color: _teksUtama)),
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(ikon, size: 13, color: _biru),
              const SizedBox(width: 4),
              Expanded(
                child: Text(sub,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 11, color: _teksKedua)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}