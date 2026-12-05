import 'package:flutter/material.dart';
import '../../application/services/auth_service.dart';
import '../../application/services/auth_session.dart';
import 'home_page.dart';
import 'register_page.dart';
import 'main_shell.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final AuthService _authService = AuthService();
  final TextEditingController _emailCtrl = TextEditingController();
  final TextEditingController _sandiCtrl = TextEditingController();

  bool _sembunyikanSandi = true;
  bool _ingatSaya = true;
  bool _sedangProses = false;

  // Warna.
  static const Color _bgPage = Color(0xFFF6F7FC);
  static const Color _brandBlue = Color(0xFF0A14E6);
  static const Color _brandBlueSoft = Color(0xFFE7EAFA);
  static const Color _textPrimary = Color(0xFF111318);
  static const Color _textSecondary = Color(0xFF5D6475);
  static const Color _borderLight = Color(0xFFE3E7F2);

  static const TextStyle _gayaTeks = TextStyle(
    color: _textPrimary,
    fontSize: 14,
  );

  @override
  void dispose() {
    _emailCtrl.dispose();
    _sandiCtrl.dispose();
    super.dispose();
  }

  // ------------------------------------------------------------
  // PROSES LOGIN
  // ------------------------------------------------------------
  Future<void> _masuk() async {
    final emailAtauHp = _emailCtrl.text.trim();
    final sandi = _sandiCtrl.text;

    if (emailAtauHp.isEmpty || sandi.isEmpty) {
      _tampilkanDialog(
          'Login Gagal', 'Email/No. WhatsApp dan kata sandi wajib diisi.');
      return;
    }

    setState(() => _sedangProses = true);

    try {
      // AuthService milikmu: mengembalikan Map data user
      final user = await _authService.login(
        emailAtauHp: emailAtauHp,
        password: sandi,
      );

      if (!mounted) return;

      final nama =
          _ambilTeks(user, ['nama_lengkap', 'name', 'nama', 'username']);

      // Simpan user yang login supaya booking & membership memakai id ini
      AuthSession.set(
        id: int.tryParse('${user['id']}') ?? 0,
        namaLengkap: nama.isEmpty ? 'Member' : nama,
        emailUser: _ambilTeks(user, ['email']),
        roleUser: _ambilTeks(user, ['role']),
      );

        Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MainShell(initialIndex: 0)),
      );
    } catch (e) {
      if (!mounted) return;
      final pesan = e.toString().replaceFirst('Exception: ', '');
      _tampilkanDialog('Login Gagal', pesan);
    } finally {
      if (mounted) {
        setState(() => _sedangProses = false);
      }
    }
  }

  /// Mengambil teks dari data user. Dicoba beberapa nama field.
  String _ambilTeks(Map<String, dynamic> data, List<String> daftarKunci) {
    for (final kunci in daftarKunci) {
      final nilai = data[kunci];
      if (nilai != null && nilai.toString().trim().isNotEmpty) {
        return nilai.toString().trim();
      }
    }
    return '';
  }

  void _tampilkanDialog(String judul, String pesan) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(judul),
        content: Text(pesan),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------
  // TAMPILAN
  // ------------------------------------------------------------
  InputDecoration _gayaInput(String hint, IconData ikon, {Widget? ikonKanan}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: _textSecondary, fontSize: 13),
      prefixIcon: Icon(ikon, color: _textSecondary, size: 20),
      suffixIcon: ikonKanan,
      filled: true,
      fillColor: _bgPage,
      contentPadding: const EdgeInsets.symmetric(vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: _borderLight),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: _borderLight),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: _brandBlue, width: 1.4),
      ),
    );
  }

  Widget _label(String teks) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        teks,
        style: const TextStyle(
          color: _textPrimary,
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  // Tombol pindah Masuk / Daftar Baru.
  Widget _buildTabMasukDaftar() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: _brandBlueSoft,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: _brandBlue,
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: const Text(
                'Masuk',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 13.5,
                ),
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const RegisterPage()),
                );
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                color: Colors.transparent,
                alignment: Alignment.center,
                child: const Text(
                  'Daftar Baru',
                  style: TextStyle(
                    color: _textSecondary,
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgPage,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const SizedBox(height: 12),
              // Logo
              Container(
                width: 56,
                height: 56,
                decoration: const BoxDecoration(
                  color: _brandBlue,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.sports_bar_rounded,
                    color: Colors.white, size: 28),
              ),
              const SizedBox(height: 8),
              const Text(
                'BILLIARDZ',
                style: TextStyle(
                  color: _textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.6,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Selamat Datang Kembali!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: _textPrimary,
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Masuk untuk reservasi meja, cek reward member, dan gabung turnamen lounge.',
                textAlign: TextAlign.center,
                style: TextStyle(color: _textSecondary, fontSize: 13),
              ),
              const SizedBox(height: 20),
              _buildTabMasukDaftar(),
              const SizedBox(height: 16),

              // Kartu form
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: _borderLight),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _label('Email atau No. WhatsApp'),
                    TextField(
                      style: _gayaTeks,
                      cursorColor: _brandBlue,
                      controller: _emailCtrl,
                      enabled: !_sedangProses,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      decoration: _gayaInput(
                        'alex@billiardz.id atau 0812xxx',
                        Icons.badge_outlined,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _label('Kata Sandi'),
                    TextField(
                      style: _gayaTeks,
                      cursorColor: _brandBlue,
                      controller: _sandiCtrl,
                      enabled: !_sedangProses,
                      obscureText: _sembunyikanSandi,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _masuk(),
                      decoration: _gayaInput(
                        'Masukkan kata sandi',
                        Icons.lock_outline,
                        ikonKanan: IconButton(
                          icon: Icon(
                            _sembunyikanSandi
                                ? Icons.visibility_off
                                : Icons.visibility,
                            size: 20,
                          ),
                          onPressed: () {
                            setState(
                                () => _sembunyikanSandi = !_sembunyikanSandi);
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Checkbox(
                              value: _ingatSaya,
                              activeColor: _brandBlue,
                              onChanged: (nilai) {
                                setState(() => _ingatSaya = nilai ?? false);
                              },
                            ),
                            const Text('Ingat Saya',
                                style: TextStyle(fontSize: 12.5)),
                          ],
                        ),
                        GestureDetector(
                          onTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text(
                                      'Fitur lupa kata sandi belum tersedia')),
                            );
                          },
                          child: const Text(
                            'Lupa Kata Sandi?',
                            style: TextStyle(
                              color: _brandBlue,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: _sedangProses ? null : _masuk,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _brandBlue,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: _sedangProses
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.4,
                                  color: Colors.white,
                                ),
                              )
                            : const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'Masuk Sekarang',
                                    style: TextStyle(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  SizedBox(width: 8),
                                  Icon(Icons.arrow_forward, size: 18),
                                ],
                              ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}