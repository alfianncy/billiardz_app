import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../application/services/wallet_store.dart';

class TopupVaPage extends StatefulWidget {
  final int nominal;
  final String idPay;

  /// 'BCA' atau 'MDR'
  final String bank;

  const TopupVaPage({
    super.key,
    required this.nominal,
    required this.idPay,
    required this.bank,
  });

  @override
  State<TopupVaPage> createState() => _TopupVaPageState();
}

class _TopupVaPageState extends State<TopupVaPage> {
  static const Color _bg = Color(0xFFFBF8FF);
  static const Color _biru = Color(0xFF0000FF);
  static const Color _tonal = Color(0xFFE8E6FA);
  static const Color _teksUtama = Color(0xFF14142B);
  static const Color _teksKedua = Color(0xFF6B6B80);
  static const Color _garis = Color(0xFFE3E1F0);

  late final String _va;
  int _sisa = 24 * 60 * 60 - 1;
  Timer? _timer;
  int _tab = 0;
  bool _sudahBayar = false; // mencegah saldo bertambah dua kali

  bool get _bca => widget.bank == 'BCA';
  String get _namaBank => _bca ? 'BCA' : 'Mandiri';
  String get _judulBank =>
      _bca ? 'BCA Virtual Account' : 'Mandiri Virtual Account';

  @override
  void initState() {
    super.initState();
    final acak = (DateTime.now().millisecondsSinceEpoch % 100000000)
        .toString()
        .padLeft(8, '0');
    final awal = _bca ? '88010812' : '89508081';
    final penuh = '$awal$acak';
    _va = '${penuh.substring(0, 4)} ${penuh.substring(4, 8)} '
        '${penuh.substring(8, 12)} ${penuh.substring(12, 16)}';

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_sisa > 0) setState(() => _sisa--);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _dua(int n) => n.toString().padLeft(2, '0');

  String get _hitungMundur =>
      '${_dua(_sisa ~/ 3600)}:${_dua((_sisa % 3600) ~/ 60)}:${_dua(_sisa % 60)}';

  String _rupiah(int v) {
    final s = v.toString();
    final b = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
      b.write(s[i]);
    }
    return 'Rp $b';
  }

  void _toast(String pesan) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(pesan), behavior: SnackBarBehavior.floating),
    );
  }

  void _salin() {
    Clipboard.setData(ClipboardData(text: _va.replaceAll(' ', '')));
    _toast('Nomor Virtual Account disalin');
  }

   Future<void> _cekStatus() async {
    if (_sudahBayar) return;
    if (_sisa <= 0) {
      _toast('Waktu pembayaran habis. Silakan buat top up baru.');
      return;
    }

    // Tambahkan saldo ke sumber saldo bersama (Profile & Pembayaran).
    _sudahBayar = true;
    WalletStore.saldo += widget.nominal;

    final now = DateTime.now();
    final idTrx =
        'TRX-BLZ-${now.millisecondsSinceEpoch.toString().substring(5)}';

    // Ganti halaman ini dengan halaman Top Up Berhasil.
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => TopupVaSuccessPage(
          nominal: widget.nominal,
          saldoBaru: WalletStore.saldo,
          metode: _judulBank,
          idTransaksi: idTrx,
          idDompet: widget.idPay,
          waktu: now,
        ),
      ),
    );
  }
  
  List<String> get _namaTab => _bca
      ? ['m-BCA (Mobile Banking)', 'ATM BCA']
      : ["Livin' by Mandiri", 'ATM Mandiri'];

  List<String> get _langkah {
    final va = _va.replaceAll(' ', '');
    final nominal = _rupiah(widget.nominal);
    if (_bca) {
      if (_tab == 0) {
        return [
          'Buka aplikasi BCA mobile & pilih m-BCA.',
          'Pilih menu m-Transfer > BCA Virtual Account.',
          'Masukkan nomor VA $va.',
          'Periksa nominal $nominal lalu masukkan PIN m-BCA.',
        ];
      }
      return [
        'Masukkan kartu ATM BCA dan PIN kamu.',
        'Pilih Transaksi Lainnya > Transfer > ke BCA Virtual Account.',
        'Masukkan nomor VA $va.',
        'Periksa nominal $nominal lalu konfirmasi pembayaran.',
      ];
    }
    if (_tab == 0) {
      return [
        "Buka aplikasi Livin' by Mandiri & login.",
        'Pilih menu Bayar > Buat Pembayaran Baru > Multipayment / Virtual Account.',
        'Masukkan nomor VA $va.',
        "Periksa nominal $nominal lalu masukkan PIN Livin' Anda.",
      ];
    }
    return [
      'Masukkan kartu ATM Mandiri dan PIN kamu.',
      'Pilih Bayar/Beli > Multipayment.',
      'Masukkan kode perusahaan dan nomor VA $va.',
      'Periksa nominal $nominal lalu konfirmasi pembayaran.',
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back_rounded,
                        color: _teksUtama, size: 24),
                  ),
                  const Expanded(
                    child: Text('Pembayaran Virtual Account',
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
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                children: [
                  _kartuTimer(),
                  const SizedBox(height: 14),
                  _kartuVa(),
                  const SizedBox(height: 14),
                  _kartuCara(),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: _garis)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton(
                      onPressed: _cekStatus,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _biru,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                      ),
                      child: const Text('Cek Status Pembayaran',
                          style: TextStyle(
                              fontSize: 15, fontWeight: FontWeight.w700)),
                    ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Ganti Metode Pembayaran',
                        style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: _teksKedua)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  BoxDecoration _dekor() => BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _garis),
      );

  Widget _kartuTimer() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: _dekor(),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: _tonal,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.schedule_rounded, color: _biru, size: 22),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text('Selesaikan pembayaran dalam',
                style: TextStyle(fontSize: 12.5, color: _teksKedua)),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(_hitungMundur,
                  style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: _teksUtama)),
              const SizedBox(height: 4),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: _tonal,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.circle, size: 6, color: _biru),
                    SizedBox(width: 4),
                    Text('MENUNGGU PEMBAYARAN',
                        style: TextStyle(
                            fontSize: 8.5,
                            fontWeight: FontWeight.w800,
                            color: _biru)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _kartuVa() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _dekor(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                decoration: BoxDecoration(
                  color: const Color(0xFF0B3B8C),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(_bca ? 'BCA' : 'MDR',
                    style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        color: Colors.white)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(_judulBank,
                    style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: _teksUtama)),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: _tonal,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: const Text('TOP UP',
                    style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                        color: _teksKedua)),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFF3F1FF),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Nomor Virtual Account',
                          style:
                              TextStyle(fontSize: 11, color: _teksKedua)),
                      const SizedBox(height: 6),
                      Text(_va,
                          style: const TextStyle(
                              fontSize: 22,
                              height: 1.25,
                              fontWeight: FontWeight.w800,
                              color: _teksUtama)),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: _salin,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 9),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.copy_rounded, size: 15, color: _biru),
                        SizedBox(width: 6),
                        Text('Salin',
                            style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                                color: _biru)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const Expanded(
                child: Text('Total Pembayaran',
                    style: TextStyle(fontSize: 13, color: _teksKedua)),
              ),
              Text(_rupiah(widget.nominal),
                  style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                      color: _biru)),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Expanded(
                child: Text('ID Dompet',
                    style: TextStyle(fontSize: 13, color: _teksKedua)),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: _tonal,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(widget.idPay,
                    style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: _teksKedua)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _kartuCara() {
    final langkah = _langkah;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _dekor(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text('Cara Pembayaran',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: _teksUtama)),
              ),
              GestureDetector(
                onTap: () => _toast(
                    'Ikuti langkah di bawah, lalu tekan Cek Status Pembayaran.'),
                child: const Icon(Icons.help_outline_rounded,
                    size: 20, color: _teksKedua),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: _tonal,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                for (int i = 0; i < _namaTab.length; i++)
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _tab = i),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: _tab == i ? Colors.white : Colors.transparent,
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: Text(_namaTab[i],
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: _tab == i ? _biru : _teksKedua)),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          for (int i = 0; i < langkah.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 22,
                    height: 22,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                        color: _tonal, shape: BoxShape.circle),
                    child: Text('${i + 1}',
                        style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: _biru)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(langkah[i],
                        style: const TextStyle(
                            fontSize: 12.5,
                            height: 1.4,
                            color: _teksUtama)),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

// ============================================================
// HALAMAN TOP UP BERHASIL
// ============================================================
class TopupVaSuccessPage extends StatelessWidget {
  final int nominal;
  final int saldoBaru;
  final String metode;
  final String idTransaksi;
  final String idDompet;
  final DateTime waktu;

  const TopupVaSuccessPage({
    super.key,
    required this.nominal,
    required this.saldoBaru,
    required this.metode,
    required this.idTransaksi,
    required this.idDompet,
    required this.waktu,
  });

  static const Color _bg = Color(0xFFFBF8FF);
  static const Color _biru = Color(0xFF0000FF);
  static const Color _teksUtama = Color(0xFF14142B);
  static const Color _teksKedua = Color(0xFF6B6B80);
  static const Color _garis = Color(0xFFE3E1F0);
  static const Color _chip = Color(0xFFDCDDFB);

  static const List<String> _bulan = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
  ];

  String _dua(int n) => n.toString().padLeft(2, '0');

  String get _teksWaktu =>
      '${waktu.day} ${_bulan[waktu.month - 1]} ${waktu.year}, ${_dua(waktu.hour)}:${_dua(waktu.minute)} WIB';

  String _rupiah(int v) {
    final s = v.toString();
    final b = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
      b.write(s[i]);
    }
    return 'Rp $b';
  }

  Future<void> _salinId(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: idTransaksi));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('ID Transaksi disalin'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Widget _baris(String kiri, Widget kanan) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(kiri,
                style: const TextStyle(fontSize: 14.5, color: _teksKedua)),
          ),
          kanan,
        ],
      ),
    );
  }

  Widget _teks(String t, {Color warna = _teksUtama, bool tebal = false}) {
    return Text(t,
        style: TextStyle(
            fontSize: 14.5,
            color: warna,
            fontWeight: tebal ? FontWeight.w800 : FontWeight.w600));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    icon: const Icon(Icons.arrow_back_rounded,
                        color: _teksUtama),
                  ),
                  const Expanded(
                    child: Center(
                      child: Text('Status Top Up',
                          style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: _teksUtama)),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    icon: const Icon(Icons.close_rounded, color: _teksUtama),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                children: [
                  const SizedBox(height: 12),
                  Center(
                    child: Container(
                      width: 128,
                      height: 128,
                      decoration: BoxDecoration(
                        color: _biru.withValues(alpha: 0.08),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Container(
                          width: 92,
                          height: 92,
                          decoration: const BoxDecoration(
                              color: _biru, shape: BoxShape.circle),
                          child: const Icon(Icons.check_circle_outline_rounded,
                              color: Colors.white, size: 52),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text('Top Up Berhasil!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: _teksUtama)),
                  const SizedBox(height: 8),
                  const Text(
                      'Saldo Billiardz Pay Anda telah bertambah\nsecara instan.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: 14.5, color: _teksKedua, height: 1.4)),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: _garis),
                    ),
                    child: Column(
                      children: [
                        const Text('NOMINAL TOP UP',
                            style: TextStyle(
                                fontSize: 11.5,
                                letterSpacing: 0.8,
                                fontWeight: FontWeight.w700,
                                color: _teksUtama)),
                        const SizedBox(height: 8),
                        Text('+${_rupiah(nominal)}',
                            style: const TextStyle(
                                fontSize: 34,
                                fontWeight: FontWeight.w800,
                                color: _biru)),
                        const Divider(height: 28, color: _garis),
                        Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: const Color(0xFFF1F1FA),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: _garis),
                              ),
                              child: const Icon(
                                  Icons.account_balance_wallet_outlined,
                                  color: _biru,
                                  size: 24),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Saldo Billiardz Pay Terbaru',
                                      style: TextStyle(
                                          fontSize: 13, color: _teksKedua)),
                                  const SizedBox(height: 2),
                                  Text(_rupiah(saldoBaru),
                                      style: const TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.w800,
                                          color: _teksUtama)),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: _chip,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(idDompet,
                                  style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFF2A2F6B))),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: _garis),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Expanded(
                              child: Text('Rincian Transaksi',
                                  style: TextStyle(
                                      fontSize: 19,
                                      fontWeight: FontWeight.w800,
                                      color: _teksUtama)),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: _chip,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.circle, size: 8, color: _biru),
                                  SizedBox(width: 6),
                                  Text('Berhasil',
                                      style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w800,
                                          color: Color(0xFF2A2F6B))),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        _baris(
                          'ID Transaksi',
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _teks(idTransaksi),
                              const SizedBox(width: 8),
                              GestureDetector(
                                onTap: () => _salinId(context),
                                child: const Icon(Icons.copy_rounded,
                                    size: 18, color: _biru),
                              ),
                            ],
                          ),
                        ),
                        _baris('Metode Pembayaran', _teks(metode)),
                        _baris('Tanggal & Waktu', _teks(_teksWaktu)),
                        const Divider(height: 24, color: _garis),
                        _baris('Nominal Top Up', _teks(_rupiah(nominal))),
                        _baris('Biaya Admin',
                            _teks('Gratis (Rp 0)', warna: _biru, tebal: true)),
                        const Divider(height: 24, color: _garis),
                        Row(
                          children: [
                            const Expanded(
                              child: Text('Total Dibayar',
                                  style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                      color: _teksUtama)),
                            ),
                            Text(_rupiah(nominal),
                                style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800,
                                    color: _teksUtama)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: _garis)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton(
                      onPressed: () => Navigator.of(context).pop(true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _biru,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                      ),
                      child: const Text('Kembali ke Billiardz Pay',
                          style: TextStyle(
                              fontSize: 15.5, fontWeight: FontWeight.w800)),
                    ),
                  ),
                  TextButton(
                    onPressed: () =>
                        Navigator.of(context).popUntil((r) => r.isFirst),
                    child: const Text('Kembali ke Beranda',
                        style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: _teksUtama)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}