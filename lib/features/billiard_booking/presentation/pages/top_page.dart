import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../application/services/auth_session.dart';
import '../../application/services/wallet_store.dart';

// ============================================================
// TOP UP BILLIARDZ PAY
// Alur: Pembayaran Virtual Account -> Cek Status Pembayaran
//       -> "Saya Sudah Bayar" -> Top Up Berhasil
// Saldo bertambah di WalletStore.saldo (sama dengan Profile & Pembayaran).
// ============================================================

const Color _bg = Color(0xFFFBF8FF);
const Color _biru = Color(0xFF0000FF);
const Color _biruMuda = Color(0xFFE7EAFA);
const Color _teksUtama = Color(0xFF14142B);
const Color _teksKedua = Color(0xFF6B6B80);
const Color _garis = Color(0xFFE3E3F2);

String _rupiah(int v) {
  final s = v.abs().toString();
  final b = StringBuffer();
  for (int i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
    b.write(s[i]);
  }
  return 'Rp $b';
}

// ============================================================
// HALAMAN PEMBAYARAN VIRTUAL ACCOUNT
// ============================================================
class TopUpPage extends StatefulWidget {
  final int nominal;
  final String bank;

  const TopUpPage({super.key, this.nominal = 250000, this.bank = 'BCA'});

  @override
  State<TopUpPage> createState() => _TopUpPageState();
}

class _TopUpPageState extends State<TopUpPage> {
  bool _sudahBayar = false; // mencegah saldo bertambah dua kali

  int get _uid => AuthSession.userId ?? 1;

  String get _nomorVA {
    final akhir = (7000 + _uid).toString().padLeft(4, '0');
    return '8801 0812 9280 $akhir';
  }

  String get _idDompet => 'BLZ-PAY-${_uid.toString().padLeft(4, '0')}';

  void _toast(String pesan) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(pesan), behavior: SnackBarBehavior.floating),
    );
  }

  Future<void> _salin() async {
    await Clipboard.setData(ClipboardData(text: _nomorVA.replaceAll(' ', '')));
    _toast('Nomor Virtual Account disalin');
  }

  Future<void> _cekStatus() async {
    if (_sudahBayar) return;

    final sudah = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cek Status Pembayaran'),
        content: Text(
          'Status: menunggu pembayaran ${_rupiah(widget.nominal)} ke ${widget.bank} Virtual Account.\n\n'
          '(Simulasi: tekan "Saya Sudah Bayar" untuk menyelesaikan top up.)',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Belum'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Saya Sudah Bayar'),
          ),
        ],
      ),
    );

    if (sudah != true || !mounted) return;

    // Tambahkan saldo ke sumber saldo bersama.
    _sudahBayar = true;
    WalletStore.saldo += widget.nominal;

    final now = DateTime.now();
    final idTrx =
        'TRX-BLZ-${now.millisecondsSinceEpoch.toString().substring(5)}';

    // Ganti halaman ini dengan halaman Top Up Berhasil.
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => TopUpSuccessPage(
          nominal: widget.nominal,
          saldoBaru: WalletStore.saldo,
          metode: '${widget.bank} Virtual Account',
          idTransaksi: idTrx,
          idDompet: _idDompet,
          waktu: now,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final langkah = [
      'Buka aplikasi m-${widget.bank} dan pilih menu m-Transfer.',
      'Pilih ${widget.bank} Virtual Account.',
      'Masukkan nomor VA ${_nomorVA.replaceAll(' ', '')}.',
      'Periksa nominal ${_rupiah(widget.nominal)} lalu masukkan PIN m-${widget.bank}.',
    ];

    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back_rounded,
                        color: _teksUtama),
                  ),
                  const Expanded(
                    child: Text('Pembayaran Virtual Account',
                        style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: _teksUtama)),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                children: [
                  // Nomor VA
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: _biruMuda,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Nomor Virtual Account',
                                  style: TextStyle(
                                      fontSize: 12, color: _teksKedua)),
                              const SizedBox(height: 6),
                              Text(_nomorVA,
                                  style: const TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w800,
                                      color: _teksUtama)),
                            ],
                          ),
                        ),
                        GestureDetector(
                          onTap: _salin,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.copy_rounded,
                                    size: 14, color: _biru),
                                SizedBox(width: 6),
                                Text('Salin',
                                    style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: _biru)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Total & ID Dompet
                  Row(
                    children: [
                      const Expanded(
                        child: Text('Total Pembayaran',
                            style:
                                TextStyle(fontSize: 14, color: _teksKedua)),
                      ),
                      Text(_rupiah(widget.nominal),
                          style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: _biru)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Expanded(
                        child: Text('ID Dompet',
                            style:
                                TextStyle(fontSize: 14, color: _teksKedua)),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: _biruMuda,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(_idDompet,
                            style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF2A2F6B))),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  // Cara pembayaran
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: _garis),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Expanded(
                              child: Text('Cara Pembayaran',
                                  style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                      color: _teksUtama)),
                            ),
                            Icon(Icons.help_outline_rounded,
                                size: 20, color: _teksKedua),
                          ],
                        ),
                        const SizedBox(height: 12),
                        for (int i = 0; i < langkah.length; i++)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 24,
                                  height: 24,
                                  alignment: Alignment.center,
                                  decoration: const BoxDecoration(
                                    color: _biruMuda,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Text('${i + 1}',
                                      style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w800,
                                          color: _biru)),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(langkah[i],
                                      style: const TextStyle(
                                          fontSize: 13.5,
                                          color: _teksUtama,
                                          height: 1.4)),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // Tombol bawah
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
                              fontSize: 15.5, fontWeight: FontWeight.w800)),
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
}

// ============================================================
// HALAMAN TOP UP BERHASIL
// ============================================================
class TopUpSuccessPage extends StatelessWidget {
  final int nominal;
  final int saldoBaru;
  final String metode;
  final String idTransaksi;
  final String idDompet;
  final DateTime waktu;

  const TopUpSuccessPage({
    super.key,
    required this.nominal,
    required this.saldoBaru,
    required this.metode,
    required this.idTransaksi,
    required this.idDompet,
    required this.waktu,
  });

  static const List<String> _bulan = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
  ];

  String _dua(int n) => n.toString().padLeft(2, '0');

  String get _teksWaktu =>
      '${waktu.day} ${_bulan[waktu.month - 1]} ${waktu.year}, ${_dua(waktu.hour)}:${_dua(waktu.minute)} WIB';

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
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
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
                    onPressed: () => Navigator.of(context).pop(),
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
                  // Ikon sukses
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
                  // Kartu nominal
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
                                color: const Color(0xFFDCDDFB),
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
                  // Rincian transaksi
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
                                color: const Color(0xFFDCDDFB),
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
            // Tombol bawah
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