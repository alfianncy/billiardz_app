import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../../application/services/auth_session.dart';
import '../../application/services/membership_service.dart';
import '../../application/services/wallet_store.dart';
import 'account_page.dart';
import 'billiardz_pay_page.dart';
import 'edit_profile_page.dart';
import 'history_page.dart';
import 'logout_page.dart';
import 'stick_page.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Data lokal (belum ada kolomnya di API dosen). Hilang saat aplikasi ditutup.
class _Lokal {
  static int get saldo => WalletStore.saldo;
  static set saldo(int v) => WalletStore.saldo = v;
  static String stick = '';
  static String bahasa = 'Indonesia';
}

class ProfilePage extends StatefulWidget {
  final Object? notifier;
  final bool showHeader;

  const ProfilePage({super.key, this.notifier, this.showHeader = true});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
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
  static const Color _biru = Color(0xFF0000FF);
  static const Color _kartu = Color(0xFFEEEBFF);
  static const Color _putih = Colors.white;
  static const Color _teksUtama = Color(0xFF14142B);
  static const Color _teksKedua = Color(0xFF6B6B80);
  static const int _hargaKupon = 500;

  Map<String, dynamic>? _user;
  Uint8List? _fotoProfil;
  MembershipData? _member;
  int _totalMain = 0;
  int? _ranking;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _muatFotoLokal();
    _muatStick();
    _muat();
  }

  Future<void> _simpanFotoLokal(Uint8List foto) async {
    final prefs = await SharedPreferences.getInstance();
    final base64Foto = base64Encode(foto);
    await prefs.setString('foto_profil', base64Foto);
  }

  Future<void> _muatFotoLokal() async {
    final prefs = await SharedPreferences.getInstance();
    final base64Foto = prefs.getString('foto_profil');

    if (base64Foto != null && mounted) {
      setState(() {
        _fotoProfil = base64Decode(base64Foto);
      });
    }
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

  Future<void> _muat() async {
    final uid = AuthSession.userId;
    if (uid == null) {
      setState(() => _loading = false);
      return;
    }
    setState(() => _loading = true);

    Map<String, dynamic>? user;
    try {
      final r = await _dio.get('/users');
      for (final u in _daftar(r.data)) {
        if ('${u['id']}' == '$uid') {
          user = u;
          break;
        }
      }
    } catch (_) {}

    MembershipData? member;
    try {
      member = await MembershipService().getMembership(uid);
    } catch (_) {}

    int? ranking;
    try {
      final r = await _dio.get('/membership');
      final list = _daftar(r.data);
      list.sort(
        (a, b) => (int.tryParse('${b['poin']}') ?? 0).compareTo(
          int.tryParse('${a['poin']}') ?? 0,
        ),
      );
      final idx = list.indexWhere((m) => '${m['user_id']}' == '$uid');
      if (idx >= 0) ranking = idx + 1;
    } catch (_) {}

    int total = 0;
    try {
      final r = await _dio.get('/reservasi');
      final now = DateTime.now();
      for (final x in _daftar(r.data)) {
        if ('${x['user_id']}' != '$uid') continue;
        final s = '${x['status']}'.toLowerCase();
        if (s.contains('batal') || s.contains('cancel')) continue;
        final t = '${x['tanggal_main']}';
        if (t.length < 10) continue;
        final tgl = DateTime.tryParse(t.substring(0, 10));
        if (tgl == null) continue;
        final jam = int.tryParse('${x['jam_mulai']}'.split(':').first) ?? 0;
        final dur = int.tryParse('${x['durasi_jam']}') ?? 1;
        final selesai = DateTime(
          tgl.year,
          tgl.month,
          tgl.day,
          jam,
        ).add(Duration(hours: dur));
        if (now.isAfter(selesai)) total++;
      }
    } catch (_) {}

    if (!mounted) return;
    setState(() {
      _user = user;
      _member = member;
      _ranking = ranking;
      _totalMain = total;
      _loading = false;
    });
  }

  String get _nama {
    final n = '${_user?['nama_lengkap'] ?? AuthSession.nama ?? ''}'.trim();
    if (n.isEmpty || n == 'null') return 'Pengguna Billiardz';
    return n;
  }

  String get _labelMember {
    final m = _member;
    if (m == null) return 'Member';
    return '${m.level} Member';
  }

  int get _poin => _member?.poin ?? 0;
  int get _kupon => _poin ~/ _hargaKupon;

  String _angka(int v) {
    final s = v.toString();
    final b = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
      b.write(s[i]);
    }
    return b.toString();
  }

  void _toast(String pesan) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(pesan), behavior: SnackBarBehavior.floating),
    );
  }

  // ------------------------------------------------------------
  // AKSI
  // ------------------------------------------------------------
  Future<void> _editProfil() async {
    final hasil = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => EditProfilePage(
          nama: _nama,
          noHp: '${_user?['no_hp'] ?? ''}'.replaceAll('null', ''),
          email: AuthSession.email ?? '',
        ),
      ),
    );

    debugPrint('HASIL EDIT PROFIL: ${hasil.runtimeType}');

    if (hasil is Uint8List && mounted) {
      setState(() {
        _fotoProfil = hasil;
      });

      await _simpanFotoLokal(hasil);
    }

    if (mounted) await _muat();
  }

  void _bukaAkun() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const AccountPage()));
  }

  void _gantiFoto() {
    _editProfil();
  }

  Future<void> _tukarHadiah() async {
    final m = _member;
    if (m == null) {
      _toast('Kamu belum menjadi member. Aktifkan di tab Member.');
      return;
    }
    if (m.poin < _hargaKupon) {
      _toast('Poin belum cukup. Minimal $_hargaKupon poin untuk 1 kupon.');
      return;
    }
    final ya = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tukar Hadiah'),
        content: Text(
          'Tukar $_hargaKupon poin dengan 1 kupon diskon? Sisa poin menjadi ${_angka(m.poin - _hargaKupon)}.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Tukar'),
          ),
        ],
      ),
    );
    if (ya != true) return;
    try {
      await MembershipService().updateMembership(m, poin: m.poin - _hargaKupon);
      _toast('Berhasil menukar $_hargaKupon poin');
      await _muat();
    } catch (e) {
      _toast('Gagal menukar poin: $e');
    }
  }

  Future<void> _topUp() async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const BilliardzPayPage()));
    if (mounted) setState(() {});
  }

  void _gunakanVoucher() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Voucher Saya'),
        content: Text(
          _kupon > 0
              ? 'Kamu punya $_kupon kupon yang bisa ditukar dari poin. Tukar lewat tombol "Tukar Hadiah", lalu pakai saat booking.'
              : 'Belum ada kupon. Kumpulkan minimal $_hargaKupon poin dari booking.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  Future<void> _muatStick() async {
    final prefs = await SharedPreferences.getInstance();
    final nama = prefs.getString('stick_nama') ?? '';
    if (!mounted) return;
    setState(() => _Lokal.stick = nama);
  }

  Future<void> _ubahGear() async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const StickPage()));
    await _muatStick();
  }

  void _bukaRiwayat() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => HistoryPage(notifier: widget.notifier)),
    );
  }

  void _infoSheet(String judul, List<String> baris) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: _putih,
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
              Text(
                judul,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: _teksUtama,
                ),
              ),
              const SizedBox(height: 10),
              for (final b in baris)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.circle, size: 7, color: _biru),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          b,
                          style: const TextStyle(
                            fontSize: 13.5,
                            color: _teksUtama,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _turnamen() => _infoSheet('Turnamen & Sparring Saya', const [
    'Belum ada turnamen yang kamu ikuti.',
    'Turnamen 8-Ball Weekend dibuka tiap Sabtu 19:00 WIB.',
    'Sparring partner bisa dicari lewat Floor Manager.',
  ]);

  void _komunitas() => _infoSheet('Teman & Komunitas Billiard', const [
    'Belum ada teman yang ditambahkan.',
    'Gabung komunitas Billiardz Senayan lewat Floor Manager.',
    'Undang temanmu main bareng saat booking.',
  ]);

  void _bahasa() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: _putih,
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
                'Bahasa & Tampilan',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: _teksUtama,
                ),
              ),
              for (final b in const ['Indonesia', 'English'])
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(b),
                  trailing: _Lokal.bahasa == b
                      ? const Icon(Icons.check_circle, color: _biru)
                      : null,
                  onTap: () {
                    setState(() => _Lokal.bahasa = b);
                    Navigator.pop(ctx);
                    _toast('Bahasa dipilih: $b');
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _keluar() async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const LogoutPage()));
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
            if (widget.showHeader) _header(),
            Expanded(
              child: RefreshIndicator(
                color: _biru,
                onRefresh: _muat,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 24),
                  children: [
                    _kartuProfil(),
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _kartuSaldo()),
                        const SizedBox(width: 12),
                        Expanded(child: _kartuVoucher()),
                      ],
                    ),
                    const SizedBox(height: 18),
                    _judul('STATISTIK CUEIST'),
                    _statistik(),
                    const SizedBox(height: 18),
                    _judul('STICK PRIBADI & PERLENGKAPAN'),
                    _perlengkapan(),
                    const SizedBox(height: 18),
                    _judul('AKTIVITAS & KOMUNITAS'),
                    _grup([
                      _menu(
                        Icons.history_rounded,
                        'Riwayat Booking & Invoice',
                        null,
                        _bukaRiwayat,
                      ),
                      _menu(
                        Icons.emoji_events_outlined,
                        'Turnamen & Sparring Saya',
                        'Lihat aktivitas turnamen',
                        _turnamen,
                      ),
                      _menu(
                        Icons.groups_rounded,
                        'Teman & Komunitas Billiard',
                        null,
                        _komunitas,
                      ),
                    ]),
                    const SizedBox(height: 18),
                    _judul('KEAMANAN & AKUN'),
                    _grup([
                      _menu(
                        Icons.translate_rounded,
                        'Bahasa & Tampilan',
                        _Lokal.bahasa,
                        _bahasa,
                      ),
                      _menu(
                        Icons.logout_rounded,
                        'Keluar',
                        'Akhiri sesi akun ini',
                        _keluar,
                        warna: const Color(0xFFDC2626),
                      ),
                    ]),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _header() {
    return Container(
      color: _bg,
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: _biru,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.sports_bar_rounded,
              color: Colors.white,
              size: 22,
            ),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Billiardz',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: _teksUtama,
                  ),
                ),
                Row(
                  children: [
                    Icon(Icons.circle, size: 8, color: _teksKedua),
                    SizedBox(width: 4),
                    Text(
                      'ARENA LOUNGE • LIVE',
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        color: _teksKedua,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => _toast('Belum ada notifikasi baru'),
            icon: const Icon(
              Icons.notifications_none_rounded,
              color: _teksUtama,
            ),
          ),
          GestureDetector(
            onTap: _bukaAkun,
            child: const CircleAvatar(
              radius: 18,
              backgroundColor: _biru,
              child: Icon(Icons.person, size: 20, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _kartuProfil() {
    final login = AuthSession.isLoggedIn;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _kartu,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: _gantiFoto,
                child: SizedBox(
                  width: 92,
                  height: 92,
                  child: Stack(
                    children: [
                      Container(
                        width: 86,
                        height: 86,
                        decoration: const BoxDecoration(
                          color: _putih,
                          shape: BoxShape.circle,
                        ),
                        child: _fotoProfil != null
                            ? ClipOval(
                                child: Image.memory(
                                  _fotoProfil!,
                                  width: 86,
                                  height: 86,
                                  fit: BoxFit.cover,
                                ),
                              )
                            : const Icon(Icons.person, size: 44, color: _biru),
                      ),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: _biru,
                            shape: BoxShape.circle,
                            border: Border.all(color: _kartu, width: 2),
                          ),
                          child: const Icon(
                            Icons.photo_camera_rounded,
                            size: 16,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: _editProfil,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 11,
                  ),
                  decoration: BoxDecoration(
                    color: _putih,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.edit_rounded, size: 16, color: _teksUtama),
                      SizedBox(width: 6),
                      Text(
                        'Edit Profil',
                        style: TextStyle(fontSize: 13.5, color: _teksUtama),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Flexible(
                child: Text(
                  _nama,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                    color: _teksUtama,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFDCDDFB),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  _labelMember,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: Color(0xFF1C2270),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            login ? 'Sesi Aktif' : 'Belum login',
            style: const TextStyle(fontSize: 13.5, color: _teksKedua),
          ),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: _tukarHadiah,
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: _putih,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: const BoxDecoration(
                      color: _biru,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.star_rounded,
                      size: 20,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _loading
                          ? 'Billiardz Points'
                          : 'Billiardz Points  •  ${_angka(_poin)}',
                      style: const TextStyle(fontSize: 14, color: _teksUtama),
                    ),
                  ),
                  const Text(
                    'Tukar Hadiah ›',
                    style: TextStyle(fontSize: 12, color: _biru),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _kartuSaldo() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _kartu,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Expanded(
                child: Text(
                  'BILLIARDZ PAY',
                  style: TextStyle(
                    fontSize: 10.5,
                    letterSpacing: 0.4,
                    color: _teksKedua,
                  ),
                ),
              ),
              Icon(
                Icons.account_balance_wallet_outlined,
                size: 18,
                color: _biru,
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            _Lokal.saldo == 0 ? 'Saldo' : 'Rp ${_angka(_Lokal.saldo)}',
            style: const TextStyle(fontSize: 20, color: _teksUtama),
          ),
          const SizedBox(height: 16),
          _tombolBiru('Top Up', Icons.add_circle_outline, _topUp),
        ],
      ),
    );
  }

  Widget _kartuVoucher() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _kartu,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Expanded(
                child: Text(
                  'VOUCHER SAYA',
                  style: TextStyle(
                    fontSize: 10.5,
                    letterSpacing: 0.4,
                    color: _teksKedua,
                  ),
                ),
              ),
              Icon(Icons.confirmation_number_outlined, size: 18, color: _biru),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            _kupon == 0 ? 'Voucher' : '$_kupon Kupon',
            style: const TextStyle(fontSize: 20, color: _teksUtama),
          ),
          const SizedBox(height: 16),
          _tombolBiru('Gunakan', null, _gunakanVoucher),
        ],
      ),
    );
  }

  Widget _tombolBiru(String teks, IconData? ikon, VoidCallback onTap) {
    return SizedBox(
      width: double.infinity,
      height: 44,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: _biru,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (ikon != null) ...[
              Icon(ikon, size: 16),
              const SizedBox(width: 6),
            ],
            Text(
              teks,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }

  Widget _judul(String teks) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
      child: Text(
        teks,
        style: const TextStyle(
          fontSize: 11.5,
          letterSpacing: 0.5,
          color: _teksKedua,
        ),
      ),
    );
  }

  Widget _statistik() {
    Widget item(String nilai, String label) {
      return Expanded(
        child: Column(
          children: [
            Text(
              nilai,
              style: const TextStyle(
                fontSize: 22,
                color: _teksUtama,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 10.5, color: _teksKedua),
            ),
          ],
        ),
      );
    }

    return GestureDetector(
      onTap: () => _infoSheet('Statistik Cueist', [
        'Total Main dihitung dari sesi booking yang sudah selesai.',
        'Ranking dihitung dari poin membership dibanding member lain.',
        'Win Rate dan High Run belum tersedia di API.',
      ]),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 8),
        decoration: BoxDecoration(
          color: _kartu,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            item(_totalMain == 0 ? '-' : '$_totalMain', 'Total Main'),
            item('-', 'Win Rate'),
            item('-', 'High Run'),
            item(_ranking == null ? '-' : '#$_ranking', 'Ranking'),
          ],
        ),
      ),
    );
  }

  Widget _perlengkapan() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _kartu,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(
                Icons.sports_gymnastics_rounded,
                size: 20,
                color: _biru,
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Perlengkapan Billiard',
                  style: TextStyle(fontSize: 16, color: _teksUtama),
                ),
              ),
              GestureDetector(
                onTap: _ubahGear,
                child: const Text(
                  'Ubah Gear',
                  style: TextStyle(fontSize: 13.5, color: _biru),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          GestureDetector(
            onTap: _ubahGear,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _kartu,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: _putih,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.straighten_rounded,
                      color: _biru,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Stick Pribadi',
                          style: TextStyle(fontSize: 15, color: _teksUtama),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _Lokal.stick.isEmpty
                              ? 'Belum ada data perlengkapan'
                              : _Lokal.stick,
                          style: const TextStyle(
                            fontSize: 12,
                            color: _teksKedua,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded, color: _teksKedua),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _grup(List<Widget> anak) {
    final isi = <Widget>[];
    for (int i = 0; i < anak.length; i++) {
      if (i > 0) isi.add(const Divider(height: 1, color: Colors.white));
      isi.add(anak[i]);
    }
    return Container(
      decoration: BoxDecoration(
        color: _kartu,
        borderRadius: BorderRadius.circular(22),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(children: isi),
    );
  }

  Widget _menu(
    IconData ikon,
    String judul,
    String? sub,
    VoidCallback onTap, {
    Color warna = _biru,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: _putih,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(ikon, color: warna, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    judul,
                    style: TextStyle(
                      fontSize: 15,
                      color: warna == _biru ? _teksUtama : warna,
                    ),
                  ),
                  if (sub != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      sub,
                      style: const TextStyle(fontSize: 12, color: _teksKedua),
                    ),
                  ],
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: _teksKedua),
          ],
        ),
      ),
    );
  }
}
