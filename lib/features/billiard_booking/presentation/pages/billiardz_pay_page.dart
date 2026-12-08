import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../application/services/auth_session.dart';
import '../../application/services/wallet_store.dart';
import 'topup_payment_page.dart';

class _Tx {
  final String judul;
  final int jumlah; // negatif = pengeluaran
  final DateTime waktu;
  final bool adaJam;
  final IconData ikon;
  const _Tx(this.judul, this.jumlah, this.waktu, this.adaJam, this.ikon);
}

class BilliardzPayPage extends StatefulWidget {
  const BilliardzPayPage({super.key});

  @override
  State<BilliardzPayPage> createState() => _BilliardzPayPageState();
}

class _BilliardzPayPageState extends State<BilliardzPayPage> {
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: 'https://apilearn.kaylabs.id/api/v1/p-10lb7nap',
      connectTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 20),
      headers: {'Accept': 'application/json'},
    ),
  );

  static const Color _bg = Color(0xFFFBF8FF);
  static const Color _biru = Color(0xFF0000FF);
  static const Color _biruMuda = Color(0xFFE7EAFA);
  static const Color _tonal = Color(0xFFEEEBFF);
  static const Color _teksUtama = Color(0xFF14142B);
  static const Color _teksKedua = Color(0xFF6B6B80);
  static const Color _garis = Color(0xFFE3E1F0);

  static const List<int> _pilihan = [50000, 100000, 250000, 500000];
  static const _bulan = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
  ];

  /// Riwayat top up (tersimpan selama aplikasi terbuka).
  static final List<_Tx> _topUpLokal = [];

  int _dipilih = 250000;
  List<_Tx> _dariApi = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _muat();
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
    } catch (_) {
      return [];
    }
  }

  Future<void> _muat() async {
    final uid = AuthSession.userId;
    if (uid == null) {
      setState(() => _loading = false);
      return;
    }

    final hasil = await Future.wait([
      _ambil('/pembayaran'),
      _ambil('/reservasi'),
      _ambil('/meja'),
    ]);

    final milik = <String, Map<String, dynamic>>{
      for (final r in hasil[1])
        if ('${r['user_id']}' == '$uid') '${r['id']}': r,
    };
    final namaMeja = <String, String>{
      for (final m in hasil[2])
        '${m['id']}': '${m['no_meja'] ?? m['id']}'.trim(),
    };

    final list = <_Tx>[];
    for (final p in hasil[0]) {
      final r = milik['${p['reservasi_id']}'];
      if (r == null) continue;
      if (!'${p['metode_bayar']}'.toLowerCase().contains('saldo')) continue;
      final t = '${p['tanggal_bayar']}';
      final tgl = DateTime.tryParse(t.length >= 10 ? t.substring(0, 10) : t);
      if (tgl == null) continue;
      final no = namaMeja['${r['meja_id']}'] ?? '${r['meja_id']}';
      final jumlah = int.tryParse('${p['jumlah_bayar']}') ?? 0;
      list.add(_Tx('Booking Meja $no', -jumlah, tgl, false, Icons.flag_rounded));
    }

    if (!mounted) return;
    setState(() {
      _dariApi = list;
      _loading = false;
    });
  }

  List<_Tx> get _semuaTx {
    final gabung = [..._topUpLokal, ..._dariApi];
    gabung.sort((a, b) => b.waktu.compareTo(a.waktu));
    return gabung;
  }

  // ------------------------------------------------------------
  // FORMAT
  // ------------------------------------------------------------
  String _angka(int v) {
    final s = v.abs().toString();
    final b = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
      b.write(s[i]);
    }
    return b.toString();
  }

  String _rupiah(int v) => 'Rp ${_angka(v)}';

  String _dua(int n) => n.toString().padLeft(2, '0');

  String _tanggal(_Tx t) {
    final d = t.waktu;
    final tgl = '${d.day} ${_bulan[d.month - 1]} ${d.year}';
    return t.adaJam ? '$tgl • ${_dua(d.hour)}:${_dua(d.minute)}' : tgl;
  }

  String get _idPay {
    final uid = AuthSession.userId;
    return 'BLZ-PAY-${(uid ?? 0).toString().padLeft(4, '0')}';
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
    Future<void> _topUp() async {
    final n = _dipilih;
    final hasil = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => TopupPaymentPage(nominal: n, idPay: _idPay),
      ),
    );
    if (hasil == null || !mounted) return;

    setState(() {
      WalletStore.saldo += n;
      _topUpLokal.add(_Tx(
          hasil, n, DateTime.now(), true, Icons.add_card_rounded));
    });
    _toast('Saldo bertambah ${_rupiah(n)}');
  }
  void _salinId() {
    Clipboard.setData(ClipboardData(text: _idPay));
    _toast('ID Billiardz Pay disalin');
  }

  void _lihatSemua() {
    final semua = _semuaTx;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: _bg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: ConstrainedBox(
          constraints:
              BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * 0.8),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Semua Riwayat Transaksi',
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: _teksUtama)),
                const SizedBox(height: 12),
                Flexible(
                  child: semua.isEmpty
                      ? const Padding(
                          padding: EdgeInsets.symmetric(vertical: 30),
                          child: Center(
                            child: Text('Belum ada transaksi',
                                style: TextStyle(color: _teksKedua)),
                          ),
                        )
                      : ListView(
                          shrinkWrap: true,
                          children: [for (final t in semua) _kartuTx(t)],
                        ),
                ),
              ],
            ),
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
    final terakhir = _semuaTx.take(3).toList();

    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Column(
          children: [
            _appBar(),
            Expanded(
              child: RefreshIndicator(
                color: _biru,
                onRefresh: _muat,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                  children: [
                    _kartuSaldo(),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        const Expanded(
                          child: Text('Top Up Cepat',
                              style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  color: _teksUtama)),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 6),
                          decoration: BoxDecoration(
                            color: _biruMuda,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: const Text('Instan',
                              style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.4,
                                  color: _biru)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 2.45,
                      children: [for (final n in _pilihan) _kotakNominal(n)],
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 54,
                      child: ElevatedButton(
                        onPressed: _topUp,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _biru,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Flexible(
                              child: Text(
                                  'Top Up Sekarang (${_rupiah(_dipilih)})',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700)),
                            ),
                            const SizedBox(width: 8),
                            const Icon(Icons.arrow_forward_rounded, size: 20),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),
                    Row(
                      children: [
                        const Expanded(
                          child: Text('Riwayat Transaksi Terakhir',
                              style: TextStyle(
                                  fontSize: 19,
                                  fontWeight: FontWeight.w800,
                                  color: _teksUtama)),
                        ),
                        GestureDetector(
                          onTap: _lihatSemua,
                          child: const Text('Lihat Semua',
                              style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: _biru)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    if (_loading)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 30),
                        child: Center(
                            child: CircularProgressIndicator(color: _biru)),
                      )
                    else if (terakhir.isEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 30),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: _garis),
                        ),
                        child: const Center(
                          child: Text('Belum ada transaksi',
                              style: TextStyle(
                                  fontSize: 13, color: _teksKedua)),
                        ),
                      )
                    else
                      for (final t in terakhir) _kartuTx(t),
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
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: const Padding(
              padding: EdgeInsets.all(4),
              child: Icon(Icons.arrow_back_rounded,
                  color: _teksUtama, size: 26),
            ),
          ),
          const Expanded(
            child: Text('Billiardz Pay',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                    color: _teksUtama)),
          ),
          GestureDetector(
            onTap: () => _toast('Saldo kamu dilindungi dan terenkripsi.'),
            child: const Padding(
              padding: EdgeInsets.all(4),
              child: Icon(Icons.verified_user_rounded, color: _biru, size: 26),
            ),
          ),
        ],
      ),
    );
  }

  Widget _kartuSaldo() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0000E6), Color(0xFF0000B0), Color(0xFF00005E)],
        ),
        boxShadow: [
          BoxShadow(
            color: _biru.withValues(alpha: 0.25),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.account_balance_wallet_outlined,
                    color: Colors.white, size: 22),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text('Saldo Billiardz Pay',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 14, color: Colors.white70)),
              ),
              GestureDetector(
                onTap: _salinId,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(_idPay,
                          style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: Colors.white)),
                      const SizedBox(width: 6),
                      const Icon(Icons.copy_rounded,
                          size: 14, color: Colors.white),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 26),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(_rupiah(WalletStore.saldo),
                style: const TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.w800,
                    color: Colors.white)),
          ),
          const SizedBox(height: 40),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: _topUp,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: _biru,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    icon: const Icon(Icons.add_rounded, size: 20),
                    label: const Text('Top Up',
                        style: TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w700)),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SizedBox(
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: _lihatSemua,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white.withValues(alpha: 0.14),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      side: BorderSide(
                          color: Colors.white.withValues(alpha: 0.3)),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    icon: const Icon(Icons.history_rounded, size: 20),
                    label: const Text('Riwayat',
                        style: TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w700)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _kotakNominal(int n) {
    final aktif = _dipilih == n;
    return GestureDetector(
      onTap: () => setState(() => _dipilih = n),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: aktif ? const Color(0xFFEDEEFF) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: aktif ? _biru : _garis, width: aktif ? 2 : 1),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(_rupiah(n),
                  style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: aktif ? FontWeight.w600 : FontWeight.w500,
                      color: aktif ? _biru : _teksUtama)),
            ),
            Icon(
              aktif ? Icons.check_circle_outline_rounded : Icons.bolt_rounded,
              size: 22,
              color: aktif ? _biru : const Color(0xFFB8B8D8),
            ),
          ],
        ),
      ),
    );
  }

  Widget _kartuTx(_Tx t) {
    final masuk = t.jumlah > 0;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _garis),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: masuk ? const Color(0xFFE3E4FC) : _tonal,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(t.ikon, color: masuk ? _biru : _teksKedua, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t.judul,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w600,
                        color: _teksUtama)),
                const SizedBox(height: 3),
                Text(_tanggal(t),
                    style: const TextStyle(fontSize: 12.5, color: _teksKedua)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('${masuk ? '+' : '-'}${_rupiah(t.jumlah)}',
                  style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w600,
                      color: masuk ? _biru : _teksUtama)),
              const SizedBox(height: 6),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: _biruMuda,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: const Text('Berhasil',
                    style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.3,
                        color: Color(0xFF3A3F8F))),
              ),
            ],
          ),
        ],
      ),
    );
  }
}