import 'package:flutter/material.dart';
import '../../application/services/auth_service.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final AuthService _authService = AuthService();
  final TextEditingController _namaCtrl = TextEditingController();
  final TextEditingController _emailCtrl = TextEditingController();
  final TextEditingController _hpCtrl = TextEditingController();
  final TextEditingController _sandiCtrl = TextEditingController();

  bool _sembunyikanSandi = true;
  bool _setujuSyarat = true;
  bool _sedangProses = false;

  // Warna.
  static const Color _bgPage = Color(0xFFF6F7FC);
  static const Color _brandBlue = Color(0xFF0A14E6);
  static const Color _textPrimary = Color(0xFF111318);
  static const Color _textSecondary = Color(0xFF5D6475);
  static const Color _borderLight = Color(0xFFE3E7F2);

  // Gaya teks di dalam kolom isian (warna gelap, tidak ikut tema).
  static const TextStyle _gayaTeks = TextStyle(
    color: _textPrimary,
    fontSize: 14,
  );

  @override
  void dispose() {
    _namaCtrl.dispose();
    _emailCtrl.dispose();
    _hpCtrl.dispose();
    _sandiCtrl.dispose();
    super.dispose();
  }

  // ------------------------------------------------------------
  // PROSES REGISTRASI
  // ------------------------------------------------------------
  Future<void> _daftar() async {
    final nama = _namaCtrl.text.trim();
    final email = _emailCtrl.text.trim();
    final hp = _hpCtrl.text.trim();
    final sandi = _sandiCtrl.text;

    // 1. Periksa isian satu per satu.
    if (nama.isEmpty || email.isEmpty || hp.isEmpty || sandi.isEmpty) {
      _tampilkanDialog('Registrasi Gagal', 'Semua kolom wajib diisi.');
      return;
    }
    if (!email.contains('@')) {
      _tampilkanDialog('Registrasi Gagal', 'Format email tidak valid.');
      return;
    }
    if (sandi.length < 6) {
      _tampilkanDialog('Registrasi Gagal', 'Kata sandi minimal 6 karakter.');
      return;
    }
    if (!_setujuSyarat) {
      _tampilkanDialog('Registrasi Gagal', 'Anda harus menyetujui Syarat & Ketentuan.');
      return;
    }

    setState(() => _sedangProses = true);

    try {
      // 2. Kirim ke API lewat AuthService.
      await _authService.register(
        nama: nama,
        noHp: hp,
        email: email,
        password: sandi,
      );

      if (!mounted) return;

      // 3. Berhasil: kembali ke halaman login.
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Akun berhasil dibuat, silakan masuk.')),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      final pesan = e.toString().replaceFirst('Exception: ', '');
      _tampilkanDialog('Registrasi Gagal', pesan);
    } finally {
      if (mounted) {
        setState(() => _sedangProses = false);
      }
    }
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgPage,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: _textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'BILLIARDZ',
          style: TextStyle(
            color: _textPrimary,
            fontSize: 15,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Buat Akun Baru',
                style: TextStyle(
                  color: _textPrimary,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Daftar sebagai member untuk reservasi meja dan dapatkan promo.',
                style: TextStyle(color: _textSecondary, fontSize: 13),
              ),
              const SizedBox(height: 18),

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
                    _label('Nama Lengkap'),
                    TextField(
                      style: _gayaTeks,
                      cursorColor: _brandBlue,
                      controller: _namaCtrl,
                      enabled: !_sedangProses,
                      textInputAction: TextInputAction.next,
                      decoration: _gayaInput('Nama lengkap', Icons.person_outline),
                    ),
                    const SizedBox(height: 14),
                    _label('Email'),
                    TextField(
                      style: _gayaTeks,
                      cursorColor: _brandBlue,
                      controller: _emailCtrl,
                      enabled: !_sedangProses,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      decoration: _gayaInput('nama@billiardz.id', Icons.mail_outline),
                    ),
                    const SizedBox(height: 14),
                    _label('No. WhatsApp / HP'),
                    TextField(
                      style: _gayaTeks,
                      cursorColor: _brandBlue,
                      controller: _hpCtrl,
                      enabled: !_sedangProses,
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.next,
                      decoration: _gayaInput('0812xxxx', Icons.phone_outlined),
                    ),
                    const SizedBox(height: 14),
                    _label('Kata Sandi'),
                    TextField(
                      style: _gayaTeks,
                      cursorColor: _brandBlue,
                      controller: _sandiCtrl,
                      enabled: !_sedangProses,
                      obscureText: _sembunyikanSandi,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _daftar(),
                      decoration: _gayaInput(
                        'Minimal 6 karakter',
                        Icons.lock_outline,
                        ikonKanan: IconButton(
                          icon: Icon(
                            _sembunyikanSandi ? Icons.visibility_off : Icons.visibility,
                            size: 20,
                          ),
                          onPressed: () {
                            setState(() => _sembunyikanSandi = !_sembunyikanSandi);
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Checkbox(
                          value: _setujuSyarat,
                          activeColor: _brandBlue,
                          onChanged: (nilai) {
                            setState(() => _setujuSyarat = nilai ?? false);
                          },
                        ),
                        const Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(top: 12),
                            child: Text(
                              'Saya menyetujui Syarat & Ketentuan serta Kebijakan Privasi Billiardz Lounge.',
                              style: TextStyle(color: _textSecondary, fontSize: 11.5),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: _sedangProses ? null : _daftar,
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
                                    'Daftar Sekarang',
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
              const SizedBox(height: 16),
              Center(
                child: GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: const Text.rich(
                    TextSpan(
                      text: 'Sudah punya akun? ',
                      style: TextStyle(color: _textSecondary, fontSize: 13),
                      children: [
                        TextSpan(
                          text: 'Masuk di Sini',
                          style: TextStyle(
                            color: _brandBlue,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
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