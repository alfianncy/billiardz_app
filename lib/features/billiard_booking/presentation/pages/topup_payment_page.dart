import 'package:flutter/material.dart';
import '../../application/services/wallet_store.dart';
import 'topup_va_page.dart';

class _Bank {
  final String kode;
  final String nama;
  const _Bank(this.kode, this.nama);
}

class TopupPaymentPage extends StatefulWidget {
  final int nominal;
  final String idPay;

  const TopupPaymentPage({
    super.key,
    required this.nominal,
    required this.idPay,
  });

  @override
  State<TopupPaymentPage> createState() => _TopupPaymentPageState();
}

class _TopupPaymentPageState extends State<TopupPaymentPage> {
  static const Color _bg = Color(0xFFFBF8FF);
  static const Color _biru = Color(0xFF0000FF);
  static const Color _tonal = Color(0xFFE8E6FA);
  static const Color _teksUtama = Color(0xFF14142B);
  static const Color _teksKedua = Color(0xFF6B6B80);
  static const Color _garis = Color(0xFFE3E1F0);

  static const List<_Bank> _bank = [
    _Bank('BCA', 'BCA Virtual Account'),
    _Bank('MDR', 'Mandiri Virtual Account'),
  ];

  int _dipilih = 0;

  String _angka(int v) {
    final s = v.toString();
    final b = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
      b.write(s[i]);
    }
    return b.toString();
  }

  String _rupiah(int v) => 'Rp ${_angka(v)}';

  Future<void> _bayar() async {
    final hasil = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => TopupVaPage(
          nominal: widget.nominal,
          idPay: widget.idPay,
          bank: _bank[_dipilih].kode,
        ),
      ),
    );
    if (hasil != null && mounted) Navigator.of(context).pop(hasil);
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
                    child: Text('Pembayaran Top Up',
                        style: TextStyle(
                            fontSize: 18,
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
                  _kartuNominal(),
                  const SizedBox(height: 22),
                  const Text('Pilih Metode Pembayaran',
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: _teksUtama)),
                  const SizedBox(height: 12),
                  const Text('VIRTUAL ACCOUNT',
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                          color: _teksKedua)),
                  const SizedBox(height: 10),
                  for (int i = 0; i < _bank.length; i++) _kartuBank(i),
                  const SizedBox(height: 14),
                  _kartuRincian(),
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
                      onPressed: _bayar,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _biru,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                      ),
                      child: Text('Bayar Sekarang • ${_rupiah(widget.nominal)}',
                          style: const TextStyle(
                              fontSize: 15, fontWeight: FontWeight.w700)),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.lock_outline_rounded,
                          size: 13, color: _teksKedua),
                      SizedBox(width: 5),
                      Text('Transaksi diproses instan & terenkripsi aman',
                          style: TextStyle(fontSize: 11, color: _teksKedua)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _kartuNominal() {
    return Container(
      padding: const EdgeInsets.all(16),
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
                child: Text('Nominal Top Up',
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
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: _teksKedua)),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(_rupiah(widget.nominal),
              style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  color: _teksUtama)),
          const Divider(height: 22, color: _garis),
          Row(
            children: [
              Expanded(
                child: Text(
                    'Saldo saat ini ${_rupiah(WalletStore.saldo)}',
                    style:
                        const TextStyle(fontSize: 12, color: _teksKedua)),
              ),
              const Text('Billiardz Pay',
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: _biru)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _kartuBank(int i) {
    final b = _bank[i];
    final aktif = _dipilih == i;
    return GestureDetector(
      onTap: () => setState(() => _dipilih = i),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: aktif ? _biru : _garis, width: aktif ? 1.6 : 1),
        ),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: _tonal,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(b.kode,
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                      color: b.kode == 'BCA'
                          ? const Color(0xFF0B3B8C)
                          : const Color(0xFF9A6A00))),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(b.nama,
                      style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: _teksUtama)),
                  const SizedBox(height: 2),
                  const Text('Verifikasi otomatis',
                      style: TextStyle(fontSize: 12, color: _teksKedua)),
                ],
              ),
            ),
            Icon(
              aktif
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked_rounded,
              color: aktif ? _biru : const Color(0xFFB8B8D0),
              size: 26,
            ),
          ],
        ),
      ),
    );
  }

  Widget _kartuRincian() {
    Widget baris(String kiri, Widget kanan) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Expanded(
              child: Text(kiri,
                  style: const TextStyle(fontSize: 13.5, color: _teksKedua)),
            ),
            kanan,
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _garis),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Rincian Pembayaran',
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: _teksUtama)),
          const SizedBox(height: 8),
          baris(
              'Nominal Top Up',
              Text(_rupiah(widget.nominal),
                  style: const TextStyle(
                      fontSize: 13.5, color: _teksUtama))),
          baris(
            'Biaya Admin',
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: _tonal,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text('Gratis (Rp 0)',
                  style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: _teksKedua)),
            ),
          ),
          const Divider(height: 20, color: _garis),
          Row(
            children: [
              const Expanded(
                child: Text('Total Pembayaran',
                    style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: _teksUtama)),
              ),
              Text(_rupiah(widget.nominal),
                  style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: _biru)),
            ],
          ),
        ],
      ),
    );
  }
} 