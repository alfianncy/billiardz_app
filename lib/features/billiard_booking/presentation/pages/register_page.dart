import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../../application/helpers/api_clients.dart';
import '../../application/helpers/user_info.dart';
import '../providers/booking_notifier.dart';
import 'home_page.dart';

class RegisterPage extends StatefulWidget {
  final BookingNotifier? notifier;

  const RegisterPage({
    super.key,
    this.notifier,
  });

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _identifierCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmPasswordCtrl = TextEditingController();

  late final BookingNotifier _bookingNotifier;
  late final bool _ownsNotifier;

  bool _agreeTerms = true;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isLoading = false;

  static const Color _bgPage = Color(0xFFF6F7FB);
  static const Color _cardBg = Color(0xFFFFFFFF);
  static const Color _softSurface = Color(0xFFECEFF7);
  static const Color _heroGradientTop = Color(0xFFE7EAFA);
  static const Color _heroGradientBottom = Color(0xFFF5F6FC);
  static const Color _brandBlue = Color(0xFF0A14E6);
  static const Color _textPrimary = Color(0xFF111318);
  static const Color _textSecondary = Color(0xFF5A6070);
  static const Color _borderLight = Color(0xFFE2E6F0);

  @override
  void initState() {
    super.initState();
    _ownsNotifier = widget.notifier == null;
    _bookingNotifier = widget.notifier ?? BookingNotifier();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _identifierCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmPasswordCtrl.dispose();
    if (_ownsNotifier) {
      _bookingNotifier.dispose();
    }
    super.dispose();
  }

  void _showSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Map<String, dynamic> _extractUserMap(dynamic rawData) {
    if (rawData is Map<String, dynamic>) {
      if (rawData['data'] is Map<String, dynamic>) {
        return rawData['data'] as Map<String, dynamic>;
      }
      return rawData;
    }
    return <String, dynamic>{};
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;

    if (!_agreeTerms) {
      _showSnackBar(
        'Centang persetujuan Syarat & Ketentuan serta Kebijakan Privasi terlebih dahulu.',
      );
      return;
    }

    final fullName = _nameCtrl.text.trim();
    final identifier = _identifierCtrl.text.trim();
    final password = _passwordCtrl.text;
    final isEmail = identifier.contains('@');
    final generatedIdUsers = DateTime.now().millisecondsSinceEpoch % 1000000;

    setState(() => _isLoading = true);

    try {
      final Response response = await ApiClient().post(
        'users',
        {
          'id_users': generatedIdUsers,
          'nama_lengkap': fullName,
          'email': isEmail ? identifier : '$identifier@billiardz.id',
          'no_hp': isEmail ? '' : identifier,
          'password': password,
          'role': 'member',
          'status': 'active',
          'created_at': DateTime.now().toIso8601String(),
        },
      );

      final Map<String, dynamic> data = _extractUserMap(response.data);
      final rawId = data['id_users'] ?? data['id'] ?? data['user_id'];
      final int? parsedId =
          rawId is int ? rawId : int.tryParse(rawId?.toString() ?? '');
      final String token =
          (data['token'] ??
                  (response.data is Map ? response.data['token'] : null) ??
                  '')
              .toString();
      final String name =
          (data['nama_lengkap'] ?? data['name'] ?? data['full_name'] ?? fullName)
              .toString();

      if (parsedId != null || token.isNotEmpty || data.isNotEmpty) {
        UserInfo.setSession(
          id: parsedId ?? generatedIdUsers,
          authToken: token.isNotEmpty ? token : identifier,
          name: name,
        );

        if (!mounted) return;
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const HomePage()),
          (route) => false,
        );
        return;
      }

      if (!mounted) return;
      _showSnackBar('Akun berhasil dibuat. Silakan masuk.');
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      final message = e.toString().replaceFirst('Exception: ', '');
      showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Registrasi Gagal'),
          content: Text(
            message.isNotEmpty
                ? message
                : 'Gagal mendaftarkan akun. Periksa kembali data kamu.',
          ),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: _brandBlue,
                foregroundColor: Colors.white,
              ),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  InputDecoration _fieldDecoration({
    required String hint,
    required IconData prefixIcon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        color: Color(0xFF98A0B3),
        fontSize: 13.5,
      ),
      prefixIcon: Icon(prefixIcon, color: _textSecondary, size: 20),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: _softSurface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: _brandBlue, width: 1.4),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back, color: _textPrimary, size: 22),
          ),
          const SizedBox(width: 4),
          Container(
            width: 30,
            height: 30,
            decoration: const BoxDecoration(
              color: _brandBlue,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: const Icon(
              Icons.sports_bar_rounded,
              color: Colors.white,
              size: 16,
            ),
          ),
          const SizedBox(width: 8),
          const Text(
            'BILLIARDZ',
            style: TextStyle(
              color: _textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.6,
            ),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: _softSurface,
              borderRadius: BorderRadius.circular(999),
            ),
            child: const Text(
              'Daftar Member',
              style: TextStyle(
                color: _brandBlue,
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_heroGradientTop, _heroGradientBottom],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: _borderLight),
      ),
      child: Column(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: const BoxDecoration(
              color: _brandBlue,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: const Text(
              '8',
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Buat Akun Billiardz',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _textPrimary,
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Daftar untuk reservasi meja lebih cepat,\nkelola booking, dan akses promo member.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _textSecondary,
              fontSize: 13,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRegisterFormCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: _borderLight),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Nama Lengkap',
              style: TextStyle(
                color: _textPrimary,
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _nameCtrl,
              style: const TextStyle(color: _textPrimary, fontSize: 14),
              decoration: _fieldDecoration(
                hint: 'Masukkan nama lengkap kamu',
                prefixIcon: Icons.person_outline,
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Nama lengkap wajib diisi';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            const Text(
              'Email atau No. WhatsApp',
              style: TextStyle(
                color: _textPrimary,
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _identifierCtrl,
              keyboardType: TextInputType.emailAddress,
              style: const TextStyle(color: _textPrimary, fontSize: 14),
              decoration: _fieldDecoration(
                hint: 'alex@billiardz.id atau 0812xxx',
                prefixIcon: Icons.alternate_email,
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Email atau No. WhatsApp wajib diisi';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            const Text(
              'Kata Sandi',
              style: TextStyle(
                color: _textPrimary,
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _passwordCtrl,
              obscureText: _obscurePassword,
              style: const TextStyle(color: _textPrimary, fontSize: 14),
              decoration: _fieldDecoration(
                hint: 'Minimal 6 karakter',
                prefixIcon: Icons.lock_outline,
                suffixIcon: IconButton(
                  onPressed: () =>
                      setState(() => _obscurePassword = !_obscurePassword),
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    color: _textSecondary,
                    size: 20,
                  ),
                ),
              ),
              validator: (value) {
                if (value == null || value.length < 6) {
                  return 'Kata sandi minimal 6 karakter';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            const Text(
              'Konfirmasi Kata Sandi',
              style: TextStyle(
                color: _textPrimary,
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _confirmPasswordCtrl,
              obscureText: _obscureConfirmPassword,
              style: const TextStyle(color: _textPrimary, fontSize: 14),
              decoration: _fieldDecoration(
                hint: 'Ulangi kata sandi',
                prefixIcon: Icons.lock_reset_outlined,
                suffixIcon: IconButton(
                  onPressed: () => setState(
                    () => _obscureConfirmPassword = !_obscureConfirmPassword,
                  ),
                  icon: Icon(
                    _obscureConfirmPassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    color: _textSecondary,
                    size: 20,
                  ),
                ),
              ),
              validator: (value) {
                if (value != _passwordCtrl.text) {
                  return 'Konfirmasi kata sandi tidak cocok';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 20,
                  height: 20,
                  child: Checkbox(
                    value: _agreeTerms,
                    activeColor: _brandBlue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _agreeTerms = value);
                      }
                    },
                  ),
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Saya menyetujui Syarat & Ketentuan serta Kebijakan Privasi Billiardz Lounge.',
                    style: TextStyle(
                      color: _textSecondary,
                      fontSize: 11.5,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            SizedBox(
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _handleRegister,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _brandBlue,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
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
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(width: 8),
                          Icon(Icons.arrow_forward, size: 18),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'Sudah punya akun? ',
                  style: TextStyle(color: _textSecondary, fontSize: 13),
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: const Text(
                    'Masuk di Sini',
                    style: TextStyle(
                      color: _brandBlue,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgPage,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                child: Column(
                  children: [
                    _buildHeroHeader(),
                    const SizedBox(height: 14),
                    _buildRegisterFormCard(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}