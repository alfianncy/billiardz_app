import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../application/services/auth_session.dart';
import 'dart:typed_data';

/// Data yang belum punya kolom di API. Tersimpan selama aplikasi terbuka.
class _ProfilLokal {
  static String username = '';
  static DateTime? lahir;
  static Set<String> game = {'9-Ball'};
}

class EditProfilePage extends StatefulWidget {
  final String nama;
  final String noHp;
  final String email;

  const EditProfilePage({
    super.key,
    this.nama = '',
    this.noHp = '',
    this.email = '',
  });

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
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
  static const Color _tonal = Color(0xFFEEEBFF);
  static const Color _garis = Color(0xFFE3E1F0);
  static const Color _teksUtama = Color(0xFF14142B);
  static const Color _teksKedua = Color(0xFF6B6B80);

  static const _bulan = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];
  static const List<String> _daftarGame = ['9-Ball', '8-Ball', 'Snooker'];

  late final TextEditingController _nama;
  late final TextEditingController _username;
  late final TextEditingController _hp;
  late final TextEditingController _email;

  Map<String, dynamic>? _userRaw;
  DateTime? _lahir;
  late Set<String> _game;
  bool _menyimpan = false;

  final ImagePicker _picker = ImagePicker();
  XFile? _fotoProfil;
  Uint8List? _fotoBytes;

  Future<void> _pilihFoto() async {
    try {
      final XFile? gambar = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );

      if (gambar == null) return;

      final bytes = await gambar.readAsBytes();

      setState(() {
        _fotoProfil = gambar;
        _fotoBytes = bytes;
      });
    } catch (e) {
      _toast('Gagal memilih foto: $e');
    }
  }

  @override
  void initState() {
    super.initState();
    _nama = TextEditingController(text: widget.nama);
    _username = TextEditingController(text: _ProfilLokal.username);
    _hp = TextEditingController(text: widget.noHp);
    _email = TextEditingController(text: widget.email);
    _lahir = _ProfilLokal.lahir;
    _game = {..._ProfilLokal.game};
    _muat();
  }

  @override
  void dispose() {
    _nama.dispose();
    _username.dispose();
    _hp.dispose();
    _email.dispose();
    super.dispose();
  }

  // ------------------------------------------------------------
  // DATA
  // ------------------------------------------------------------
  Future<void> _muat() async {
    final uid = AuthSession.userId;
    if (uid == null) return;
    try {
      final r = await _dio.get('/users');
      dynamic isi = r.data;
      if (isi is Map && isi['data'] is List) isi = isi['data'];
      if (isi is! List) return;
      for (final u in isi) {
        if (u is Map && '${u['id']}' == '$uid') {
          final data = Map<String, dynamic>.from(u);
          if (!mounted) return;
          setState(() {
            _userRaw = data;
            if (_nama.text.trim().isEmpty ||
                _nama.text == 'Pengguna Billiardz') {
              _nama.text = '${data['nama_lengkap'] ?? ''}';
            }
            if (_hp.text.trim().isEmpty) {
              _hp.text = '${data['no_hp'] ?? ''}'.replaceAll('null', '');
            }
            if (_email.text.trim().isEmpty) {
              _email.text = '${data['email'] ?? ''}'.replaceAll('null', '');
            }
          });
          break;
        }
      }
    } catch (_) {}
  }

  void _toast(String pesan) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(pesan), behavior: SnackBarBehavior.floating),
    );
  }

  String _tanggal(DateTime d) => '${d.day} ${_bulan[d.month - 1]} ${d.year}';

  Future<void> _pilihTanggal() async {
    final sekarang = DateTime.now();
    final hasil = await showDatePicker(
      context: context,
      initialDate: _lahir ?? DateTime(sekarang.year - 20, 1, 1),
      firstDate: DateTime(1940),
      lastDate: sekarang,
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: Theme.of(ctx).colorScheme.copyWith(primary: _biru),
        ),
        child: child!,
      ),
    );
    if (hasil != null) setState(() => _lahir = hasil);
  }

  void _toggleGame(String g) {
    setState(() {
      if (_game.contains(g)) {
        if (_game.length == 1) {
          _toast('Pilih minimal 1 preferensi permainan.');
          return;
        }
        _game.remove(g);
      } else {
        _game.add(g);
      }
    });
  }

  Future<void> _simpan() async {
    if (_menyimpan) return;
    final nama = _nama.text.trim();
    final hp = _hp.text.trim();
    final email = _email.text.trim();

    if (nama.isEmpty) {
      _toast('Nama lengkap tidak boleh kosong.');
      return;
    }
    if (email.isNotEmpty && !email.contains('@')) {
      _toast('Format email belum benar.');
      return;
    }
    if (_userRaw == null) {
      _toast('Data akun belum dimuat. Login ulang lalu coba lagi.');
      return;
    }

    setState(() => _menyimpan = true);
    try {
      final body = Map<String, dynamic>.from(_userRaw!)
        ..remove('id')
        ..['nama_lengkap'] = nama
        ..['no_hp'] = hp
        ..['email'] = email;
      await _dio.put('/users/${_userRaw!['id']}', data: body);

      _ProfilLokal.username = _username.text.trim();
      _ProfilLokal.lahir = _lahir;
      _ProfilLokal.game = {..._game};

      AuthSession.set(
        id: AuthSession.userId ?? 0,
        namaLengkap: nama,
        emailUser: email,
        roleUser: AuthSession.role ?? 'member',
      );

      _toast('Profil berhasil diperbarui');
      if (mounted) Navigator.of(context).pop(_fotoBytes ?? true);
      return;
    } on DioException catch (e) {
      _toast(
        'Gagal menyimpan: server menjawab kode ${e.response?.statusCode ?? '-'}',
      );
    } catch (e) {
      _toast('Gagal menyimpan: $e');
    }
    if (mounted) setState(() => _menyimpan = false);
  }

  // ============================================================
  // TAMPILAN
  // ============================================================
  @override
  Widget build(BuildContext context) {
    final nama = _nama.text.trim().isEmpty ? 'Pengguna Billiardz' : _nama.text;

    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Column(
          children: [
            _appBar(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                children: [
                  _foto(nama),
                  const SizedBox(height: 18),
                  _seksi(Icons.person_outline_rounded, 'INFORMASI PRIBADI', [
                    _field(
                      'Nama Lengkap',
                      _nama,
                      capital: TextCapitalization.words,
                      onChanged: (_) => setState(() {}),
                    ),
                    _field('Username', _username, hint: '@username'),
                    _fieldTanggal(),
                  ]),
                  const SizedBox(height: 14),
                  _seksi(Icons.contact_phone_outlined, 'KONTAK', [
                    _field(
                      'Nomor WhatsApp',
                      _hp,
                      tipe: TextInputType.phone,
                      hint: '+62 812-xxxx-xxxx',
                    ),
                    _field('Email', _email, tipe: TextInputType.emailAddress),
                  ]),
                  const SizedBox(height: 14),
                  _preferensi(),
                ],
              ),
            ),
            _barSimpan(),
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
            child: Container(
              width: 36,
              height: 36,
              decoration: const BoxDecoration(
                color: _tonal,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.arrow_back_rounded,
                color: _teksUtama,
                size: 20,
              ),
            ),
          ),
          const Expanded(
            child: Text(
              'Edit Profil',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w800,
                color: _teksUtama,
              ),
            ),
          ),
          const SizedBox(width: 36),
        ],
      ),
    );
  }

  Widget _foto(String nama) {
    return Column(
      children: [
        const SizedBox(height: 8),
        GestureDetector(
          onTap: _pilihFoto,
          child: SizedBox(
            width: 108,
            height: 108,
            child: Stack(
              children: [
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: _biru, width: 3),
                  ),
                  child: _fotoBytes != null
                      ? ClipOval(
                          child: Image.memory(
                            _fotoBytes!,
                            width: 100,
                            height: 100,
                            fit: BoxFit.cover,
                          ),
                        )
                      : const Icon(Icons.person, size: 52, color: _biru),
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: _biru,
                      shape: BoxShape.circle,
                      border: Border.all(color: _bg, width: 3),
                    ),
                    child: const Icon(
                      Icons.photo_camera_rounded,
                      size: 17,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          nama,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: _teksUtama,
          ),
        ),
        const SizedBox(height: 2),
        const Text(
          'Ketuk ikon kamera untuk mengganti foto',
          style: TextStyle(fontSize: 12, color: _teksKedua),
        ),
      ],
    );
  }

  Widget _seksi(IconData ikon, String judul, List<Widget> isi) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _garis),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(ikon, size: 16, color: _biru),
              const SizedBox(width: 8),
              Text(
                judul,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                  color: _teksKedua,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...isi,
        ],
      ),
    );
  }

  InputDecoration _dekorField({String? hint, Widget? suffix}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(fontSize: 14, color: Color(0xFFA0A0BC)),
      suffixIcon: suffix,
      filled: true,
      fillColor: _tonal,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _biru, width: 1.4),
      ),
    );
  }

  Widget _label(String teks) {
    return Padding(
      padding: const EdgeInsets.only(left: 2, bottom: 6),
      child: Text(
        teks,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: _teksUtama,
        ),
      ),
    );
  }

  Widget _field(
    String label,
    TextEditingController c, {
    TextInputType? tipe,
    String? hint,
    TextCapitalization capital = TextCapitalization.none,
    ValueChanged<String>? onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _label(label),
          TextField(
            controller: c,
            keyboardType: tipe,
            textCapitalization: capital,
            onChanged: onChanged,
            cursorColor: _biru,
            style: const TextStyle(fontSize: 15, color: _teksUtama),
            decoration: _dekorField(hint: hint),
          ),
        ],
      ),
    );
  }

  Widget _fieldTanggal() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _label('Tanggal Lahir'),
          GestureDetector(
            onTap: _pilihTanggal,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              decoration: BoxDecoration(
                color: _tonal,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      _lahir == null ? 'Pilih tanggal' : _tanggal(_lahir!),
                      style: TextStyle(
                        fontSize: 15,
                        color: _lahir == null
                            ? const Color(0xFFA0A0BC)
                            : _teksUtama,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.calendar_today_outlined,
                    size: 18,
                    color: _teksKedua,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _preferensi() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _garis),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.sports_esports_outlined, size: 16, color: _biru),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'PREFERENSI PERMAINAN',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                    color: _teksKedua,
                  ),
                ),
              ),
              Text(
                'Pilih minimal 1',
                style: TextStyle(fontSize: 11.5, color: _teksKedua),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [for (final g in _daftarGame) _chipGame(g)],
          ),
        ],
      ),
    );
  }

  Widget _chipGame(String g) {
    final aktif = _game.contains(g);
    return GestureDetector(
      onTap: () => _toggleGame(g),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          color: aktif ? const Color(0xFFE6E7FF) : _tonal,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: aktif ? _biru : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (aktif) ...[
              const Icon(Icons.check_rounded, size: 16, color: _biru),
              const SizedBox(width: 6),
            ],
            Text(
              g,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: aktif ? _biru : _teksKedua,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _barSimpan() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: _garis)),
      ),
      child: SizedBox(
        width: double.infinity,
        height: 54,
        child: ElevatedButton(
          onPressed: _menyimpan ? null : _simpan,
          style: ElevatedButton.styleFrom(
            backgroundColor: _biru,
            foregroundColor: Colors.white,
            disabledBackgroundColor: const Color(0xFFB8B8E0),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: _menyimpan
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text(
                  'Simpan Perubahan',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
        ),
      ),
    );
  }
}
