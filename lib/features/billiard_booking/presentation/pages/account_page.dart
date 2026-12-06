import 'package:flutter/material.dart';
import '../../application/services/auth_session.dart';
import 'billiardz_pay_page.dart';
import 'edit_profile_page.dart';

class AccountPage extends StatelessWidget {
  const AccountPage({super.key});

  static const Color _bg = Color(0xFFFBF8FF);
  static const Color _biru = Color(0xFF0000FF);
  static const Color _kartu = Color(0xFFEEEBFF);
  static const Color _teksUtama = Color(0xFF14142B);
  static const Color _teksKedua = Color(0xFF6B6B80);

  Widget _menu(BuildContext context, IconData ikon, String judul,
      String sub, Widget tujuan) {
    return InkWell(
      onTap: () => Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => tujuan)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12)),
              child: Icon(ikon, color: _biru, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(judul,
                      style:
                          const TextStyle(fontSize: 15, color: _teksUtama)),
                  const SizedBox(height: 2),
                  Text(sub,
                      style: const TextStyle(
                          fontSize: 12, color: _teksKedua)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: _teksKedua),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final nama = (AuthSession.nama ?? '').trim();
    final email = (AuthSession.email ?? '').trim();

    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        surfaceTintColor: _bg,
        elevation: 0,
        iconTheme: const IconThemeData(color: _teksUtama),
        title: const Text('Akun Saya',
            style: TextStyle(
                color: _teksUtama, fontSize: 18, fontWeight: FontWeight.w700)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: _kartu,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              children: [
                Container(
                  width: 90,
                  height: 90,
                  decoration: const BoxDecoration(
                      color: Colors.white, shape: BoxShape.circle),
                  child: const Icon(Icons.person, size: 46, color: _biru),
                ),
                const SizedBox(height: 12),
                Text(nama.isEmpty ? 'Pengguna Billiardz' : nama,
                    style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: _teksUtama)),
                const SizedBox(height: 4),
                Text(email.isEmpty ? 'Belum login' : email,
                    style: const TextStyle(
                        fontSize: 13, color: _teksKedua)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              color: _kartu,
              borderRadius: BorderRadius.circular(22),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                _menu(
                  context,
                  Icons.edit_rounded,
                  'Edit Profil',
                  'Ubah nama, nomor HP, dan email',
                  EditProfilePage(nama: nama, email: email),
                ),
                const Divider(height: 1, color: Colors.white),
                _menu(
                  context,
                  Icons.account_balance_wallet_outlined,
                  'Billiardz Pay',
                  'Lihat saldo dan top up',
                  const BilliardzPayPage(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}