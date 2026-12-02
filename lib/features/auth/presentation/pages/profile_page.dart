import 'package:flutter/material.dart';
import 'booking_page.dart';
import 'history_page.dart';
import 'login_page.dart';
import 'membership_page.dart';

// ============================================================
//  WARNA
// ============================================================
class _C {
  static const blue = Color(0xFF1B1FD8);
  static const deep = Color(0xFF0B0BBF);
  static const indigo = Color(0xFF3F4AA8);
  static const ink = Color(0xFF14172B);
  static const bg = Color(0xFFF8F7FF);
  static const panel = Color(0xFFEBEBFA);
  static const lavender = Color(0xFFE2E3F8);
  static const tonal = Color(0xFFF1F1FA);
  static const line = Color(0xFFE4E6F2);
  static const muted = Color(0xFF666B88);
  static const green = Color(0xFF1FB36B);
  static const logoutBg = Color(0xFFFFD9D6);
  static const logoutFg = Color(0xFFB3261E);
}

const _shadow = [
  BoxShadow(color: Color(0x141B1FD8), blurRadius: 18, offset: Offset(0, 6)),
];

String _num(int v) =>
    v.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]}.');

const _cabang = [
  'Billiardz Senayan Lt. 3',
  'Billiardz Kemang',
  'Billiardz Kelapa Gading',
];
const _gameOpsi = ['8-Ball', '9-Ball', '10-Ball', 'Snooker'];
const _bahasaOpsi = ['Indonesia', 'English'];
const _temaOpsi = ['Terang', 'Gelap', 'Ikuti Sistem'];

// ============================================================
//  HALAMAN PROFIL
// ============================================================
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});
  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  // --- data akun (dummy — ganti dengan data login/API) ---
  static const _idUser = 'BILL-8829-0192';
  String _nama = 'Alex Pratama';
  String _username = 'alexpratama_cue';
  final int _poin = 1450;
  int _saldo = 250000;
  final int _kupon = 3;

  // --- gear ---
  String _stick = 'Predator Revo 12.4mm Carbon';
  String _chalk = 'Taom V10 Chalk';
  String _tip = 'Kamui Black S';

  // --- preferensi ---
  int _arena = 0;
  String _game = '9-Ball';
  String _mejaFavorit = 'Rasson Ox 9ft';
  bool _reminder = true;
  String _bahasa = 'Indonesia';
  String _tema = 'Gelap';

  String get _musim {
    final n = DateTime.now();
    final kemarau = n.month >= 4 && n.month <= 9;
    return '${kemarau ? 'Musim Kemarau' : 'Musim Hujan'} ${n.year}';
  }

  String get _inisial {
    final p = _nama.trim().split(RegExp(r'\s+'));
    if (p.isEmpty || p.first.isEmpty) return '?';
    return (p.first[0] + (p.length > 1 ? p.last[0] : '')).toUpperCase();
  }

  void _snack(String t) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
          content: Text(t),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2)));
  }

  void _push(Widget w) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => w));

  // ---------- helper sheet ----------
  Future<void> _sheet(String judul, Widget Function(BuildContext, StateSetter) isi,
      {String? sub}) {
    return showModalBottomSheet(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(judul,
                        style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: _C.ink)),
                    if (sub != null)
                      Text(sub,
                          style:
                              const TextStyle(fontSize: 12, color: _C.muted)),
                    const SizedBox(height: 14),
                    isi(ctx, setS),
                  ]),
            ),
          ),
        ),
      ),
    );
  }

  Widget _field(TextEditingController c, String label, {String? prefix}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextField(
          controller: c,
          decoration: InputDecoration(
            labelText: label,
            prefixText: prefix,
            filled: true,
            fillColor: _C.tonal,
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none),
          ),
        ),
      );

  Widget _tombolSimpan(String t, VoidCallback onTap) => SizedBox(
        width: double.infinity,
        height: 50,
        child: FilledButton(
          onPressed: onTap,
          style: FilledButton.styleFrom(
              backgroundColor: _C.deep,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12))),
          child: Text(t, style: const TextStyle(fontWeight: FontWeight.w800)),
        ),
      );

  Widget _pilihan(List<String> opsi, String aktif, void Function(String) pilih) =>
      Wrap(spacing: 8, runSpacing: 8, children: [
        for (final o in opsi)
          ChoiceChip(
            label: Text(o),
            selected: o == aktif,
            showCheckmark: false,
            onSelected: (_) => pilih(o),
            selectedColor: _C.blue,
            backgroundColor: _C.tonal,
            side: BorderSide.none,
            labelStyle: TextStyle(
                fontWeight: FontWeight.w700,
                color: o == aktif ? Colors.white : _C.ink),
          ),
      ]);

  // ---------- aksi ----------
  void _editProfil() {
    final n = TextEditingController(text: _nama);
    final u = TextEditingController(text: _username);
    _sheet('Edit Profil', (ctx, setS) {
      return Column(children: [
        _field(n, 'Nama lengkap'),
        _field(u, 'Username', prefix: '@'),
        _tombolSimpan('Simpan perubahan', () {
          if (n.text.trim().isEmpty || u.text.trim().isEmpty) {
            _snack('Nama dan username tidak boleh kosong');
            return;
          }
          setState(() {
            _nama = n.text.trim();
            _username = u.text.trim().replaceFirst('@', '');
          });
          Navigator.pop(ctx);
          _snack('Profil diperbarui');
        }),
      ]);
    });
  }

  void _gantiFoto() {
    _sheet('Foto profil', (ctx, setS) {
      Widget opsi(IconData i, String t) => ListTile(
            contentPadding: EdgeInsets.zero,
            leading: CircleAvatar(
                backgroundColor: _C.lavender,
                child: Icon(i, color: _C.blue, size: 20)),
            title: Text(t, style: const TextStyle(fontWeight: FontWeight.w700)),
            onTap: () {
              Navigator.pop(ctx);
              // TODO: sambungkan dengan paket image_picker
              _snack('$t — butuh paket image_picker');
            },
          );
      return Column(children: [
        opsi(Icons.photo_camera_outlined, 'Ambil foto'),
        opsi(Icons.photo_library_outlined, 'Pilih dari galeri'),
      ]);
    });
  }

  void _topUp() {
    int? pilih = 100000;
    _sheet('Top Up Billiardz Pay', sub: 'Saldo saat ini: Rp ${_num(_saldo)}',
        (ctx, setS) {
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final v in const [50000, 100000, 250000, 500000])
            ChoiceChip(
              label: Text('Rp ${_num(v)}'),
              selected: pilih == v,
              showCheckmark: false,
              onSelected: (_) => setS(() => pilih = v),
              selectedColor: _C.blue,
              backgroundColor: _C.tonal,
              side: BorderSide.none,
              labelStyle: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: pilih == v ? Colors.white : _C.ink),
            ),
        ]),
        const SizedBox(height: 16),
        _tombolSimpan('Top Up sekarang', () {
          if (pilih == null) return;
          setState(() => _saldo += pilih!);
          Navigator.pop(ctx);
          _snack('Top up Rp ${_num(pilih!)} berhasil');
          // TODO: sambungkan ke API pembayaran / top up
        }),
      ]);
    });
  }

  void _voucher() {
    const daftar = [
      ('Diskon Sewa Meja 15%', 'Berlaku sampai akhir bulan'),
      ('Gratis Sewa Stick Carbon', 'Berlaku 1 kali pakai'),
      ('Free Welcome Drink', 'Tunjukkan saat check-in'),
    ];
    _sheet('Voucher saya', sub: '$_kupon kupon aktif', (ctx, setS) {
      return Column(children: [
        for (final k in daftar)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const CircleAvatar(
                backgroundColor: _C.lavender,
                child: Icon(Icons.confirmation_number_outlined,
                    color: _C.blue, size: 20)),
            title: Text(k.$1,
                style: const TextStyle(
                    fontWeight: FontWeight.w800, fontSize: 14)),
            subtitle: Text(k.$2, style: const TextStyle(fontSize: 12)),
            trailing: OutlinedButton(
              onPressed: () {
                Navigator.pop(ctx);
                _push(const BookingPage());
              },
              style: OutlinedButton.styleFrom(
                  foregroundColor: _C.blue,
                  side: const BorderSide(color: _C.line),
                  minimumSize: const Size(0, 34),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10))),
              child: const Text('Pakai',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
            ),
          ),
      ]);
    });
  }

  void _ubahGear() {
    final a = TextEditingController(text: _stick);
    final b = TextEditingController(text: _chalk);
    final c = TextEditingController(text: _tip);
    _sheet('Ubah Gear', (ctx, setS) {
      return Column(children: [
        _field(a, 'Stick utama'),
        _field(b, 'Chalk'),
        _field(c, 'Tip leather'),
        _tombolSimpan('Simpan gear', () {
          setState(() {
            if (a.text.trim().isNotEmpty) _stick = a.text.trim();
            if (b.text.trim().isNotEmpty) _chalk = b.text.trim();
            if (c.text.trim().isNotEmpty) _tip = c.text.trim();
          });
          Navigator.pop(ctx);
          _snack('Gear diperbarui');
        }),
      ]);
    });
  }

  void _turnamen() {
    _sheet('Turnamen & Sparring Saya', (ctx, setS) {
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
              color: _C.tonal, borderRadius: BorderRadius.circular(14)),
          child: Row(children: [
            const CircleAvatar(
                backgroundColor: _C.lavender,
                child: Icon(Icons.emoji_events_outlined, color: _C.blue)),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Senayan Cup',
                    style: TextStyle(
                        fontWeight: FontWeight.w800, color: _C.ink)),
                Text('9-Ball • Billiardz Senayan Lt. 3',
                    style: TextStyle(fontSize: 12, color: _C.muted)),
              ]),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(
                  color: _C.lavender, borderRadius: BorderRadius.circular(8)),
              child: const Text('Terdaftar',
                  style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      color: _C.blue)),
            ),
          ]),
        ),
        const SizedBox(height: 14),
        _tombolSimpan('Cari sparring partner', () {
          Navigator.pop(ctx);
          _snack('Mencari lawan sparring di Senayan…');
        }),
      ]);
    });
  }

  void _teman() {
    const teman = [
      ('Rizky Maulana', '9-Ball • Online'),
      ('Dimas Pratama', '8-Ball • Main di Senayan'),
      ('Sari Wulandari', 'Snooker • Offline'),
    ];
    _sheet('Teman & Komunitas Biliard', sub: '${teman.length} teman', (ctx, setS) {
      return Column(children: [
        for (final t in teman)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: CircleAvatar(
                backgroundColor: _C.lavender,
                child: Text(t.$1[0],
                    style: const TextStyle(
                        fontWeight: FontWeight.w800, color: _C.blue))),
            title: Text(t.$1,
                style: const TextStyle(
                    fontWeight: FontWeight.w800, fontSize: 14)),
            subtitle: Text(t.$2, style: const TextStyle(fontSize: 12)),
            trailing: TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                _snack('Ajakan main dikirim ke ${t.$1}');
              },
              child: const Text('Ajak main',
                  style: TextStyle(fontWeight: FontWeight.w800)),
            ),
          ),
      ]);
    });
  }

  void _pilihArena() {
    _sheet('Home Arena Favorit', (ctx, setS) {
      return Column(children: [
        for (var i = 0; i < _cabang.length; i++)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.location_on_outlined,
                color: i == _arena ? _C.blue : _C.muted),
            title: Text(_cabang[i],
                style: const TextStyle(fontWeight: FontWeight.w700)),
            trailing: i == _arena
                ? const Icon(Icons.check_circle, color: _C.blue)
                : null,
            onTap: () {
              setState(() => _arena = i);
              Navigator.pop(ctx);
            },
          ),
      ]);
    });
  }

  void _pilihMejaGame() {
    final c = TextEditingController(text: _mejaFavorit);
    _sheet('Meja & Game Favorit', (ctx, setS) {
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('GAME',
            style: TextStyle(
                fontSize: 10.5,
                letterSpacing: 1,
                fontWeight: FontWeight.w800,
                color: _C.muted)),
        const SizedBox(height: 8),
        _pilihan(_gameOpsi, _game, (v) {
          setState(() => _game = v);
          setS(() {});
        }),
        const SizedBox(height: 16),
        _field(c, 'Meja favorit'),
        _tombolSimpan('Simpan', () {
          if (c.text.trim().isNotEmpty) {
            setState(() => _mejaFavorit = c.text.trim());
          }
          Navigator.pop(ctx);
        }),
      ]);
    });
  }

  void _pilihTampilan() {
    _sheet('Bahasa & Tampilan', (ctx, setS) {
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('BAHASA',
            style: TextStyle(
                fontSize: 10.5,
                letterSpacing: 1,
                fontWeight: FontWeight.w800,
                color: _C.muted)),
        const SizedBox(height: 8),
        _pilihan(_bahasaOpsi, _bahasa, (v) {
          setState(() => _bahasa = v);
          setS(() {});
        }),
        const SizedBox(height: 16),
        const Text('MODE TAMPILAN',
            style: TextStyle(
                fontSize: 10.5,
                letterSpacing: 1,
                fontWeight: FontWeight.w800,
                color: _C.muted)),
        const SizedBox(height: 8),
        _pilihan(_temaOpsi, _tema, (v) {
          setState(() => _tema = v);
          setS(() {});
        }),
        const SizedBox(height: 18),
        _tombolSimpan('Selesai', () => Navigator.pop(ctx)),
      ]);
    });
  }

  void _keluar() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar dari akun?'),
        content: const Text(
            'Kamu perlu masuk lagi untuk melihat booking dan membership.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: _C.logoutFg),
            onPressed: () {
              Navigator.pop(ctx);
              // TODO: kirim event logout ke AuthBloc bila sudah ada,
              // contoh: context.read<AuthBloc>().add(LogoutRequested());
              Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginPage()),
                  (r) => false);
            },
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
  }

  // ============================================================
  //  BUILD
  // ============================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _C.bg,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          _topBar(),
          const SizedBox(height: 14),
          _kartuProfil(),
          const SizedBox(height: 18),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: _kartuPay()),
            const SizedBox(width: 14),
            Expanded(child: _kartuVoucher()),
          ]),
          const SizedBox(height: 22),
          _statistik(),
          const SizedBox(height: 18),
          _gear(),
          const SizedBox(height: 22),
          _label('AKTIVITAS & KOMUNITAS'),
          _grup([
            _menu(Icons.history, 'Riwayat Booking & Invoice',
                onTap: () => _push(const HistoryPage())),
            _menu(Icons.emoji_events_outlined, 'Turnamen & Sparring Saya',
                sub: '1 Terdaftar (Senayan Cup)',
                subBiru: true,
                onTap: _turnamen),
            _menu(Icons.groups_2_outlined, 'Teman & Komunitas Biliard',
                onTap: _teman),
          ]),
          const SizedBox(height: 22),
          _label('PREFERENSI BERMAIN & ARENA'),
          _grup([
            _menu(Icons.location_on_outlined, 'Home Arena Favorit',
                sub: _cabang[_arena], onTap: _pilihArena),
            _menu(Icons.table_restaurant_outlined, 'Meja & Game Favorit',
                sub: '$_game • $_mejaFavorit', onTap: _pilihMejaGame),
            _menu(Icons.notifications_active_outlined,
                'Notifikasi & Reminder Booking',
                sub: _reminder
                    ? 'Pengingat 30 menit sebelum sesi'
                    : 'Pengingat dinonaktifkan',
                trailing: Switch(
                  value: _reminder,
                  activeColor: Colors.white,
                  activeTrackColor: _C.blue,
                  onChanged: (v) {
                    setState(() => _reminder = v);
                    _snack(v ? 'Reminder diaktifkan' : 'Reminder dinonaktifkan');
                  },
                ),
                onTap: () => setState(() => _reminder = !_reminder)),
          ]),
          const SizedBox(height: 22),
          _label('KEAMANAN & AKUN'),
          _grup([
            _menu(Icons.translate, 'Bahasa & Tampilan',
                sub: '$_bahasa • Mode $_tema', onTap: _pilihTampilan),
          ]),
          const SizedBox(height: 22),
          SizedBox(
            height: 54,
            child: FilledButton(
              onPressed: _keluar,
              style: FilledButton.styleFrom(
                  backgroundColor: _C.logoutBg,
                  foregroundColor: _C.logoutFg,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14))),
              child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(Icons.logout, size: 19),
                SizedBox(width: 10),
                Text('Keluar dari Akun',
                    style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800)),
              ]),
            ),
          ),
          const SizedBox(height: 18),
          const Center(
            child: Text.rich(
              TextSpan(
                  style: TextStyle(fontSize: 11, height: 1.6, color: _C.muted),
                  children: [
                    TextSpan(
                        text: 'v2.4.1 (Build 120) Billiardz Arena ID\n',
                        style: TextStyle(fontWeight: FontWeight.w800)),
                    TextSpan(text: 'Crafted for Masters of the Cue'),
                  ]),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  // ---------- Top bar ----------
  Widget _topBar() => Row(children: [
        Container(
          width: 42,
          height: 42,
          alignment: Alignment.center,
          decoration: BoxDecoration(
              color: _C.blue, borderRadius: BorderRadius.circular(12)),
          child: const Text('B',
              style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: Colors.white)),
        ),
        const SizedBox(width: 10),
        const Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Billiardz',
                style: TextStyle(
                    fontSize: 18, fontWeight: FontWeight.w800, color: _C.ink)),
            Row(children: [
              Icon(Icons.circle, size: 7, color: _C.blue),
              SizedBox(width: 5),
              Text('ARENA LOUNGE • LIVE',
                  style: TextStyle(
                      fontSize: 9.5,
                      letterSpacing: .8,
                      fontWeight: FontWeight.w800,
                      color: _C.blue)),
            ]),
          ]),
        ),
        IconButton(
            onPressed: () => _snack('Belum ada notifikasi baru'),
            icon: const Icon(Icons.notifications_none_rounded, color: _C.ink)),
        const CircleAvatar(
            radius: 18,
            backgroundColor: _C.deep,
            child: Icon(Icons.person, size: 20, color: Colors.white)),
      ]);

  // ---------- Kartu profil ----------
  Widget _kartuProfil() => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFE4E5FA), Color(0xFFF3F3FF)],
          ),
          boxShadow: _shadow,
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            GestureDetector(
              onTap: _gantiFoto,
              child: SizedBox(
                width: 84,
                height: 84,
                child: Stack(clipBehavior: Clip.none, children: [
                  Container(
                    width: 80,
                    height: 80,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFF2B2FE0), Color(0xFF0F1B4D)]),
                    ),
                    child: Text(_inisial,
                        style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: Colors.white)),
                  ),
                  Positioned(
                    left: 0,
                    top: 0,
                    child: Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                          color: _C.green,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2)),
                    ),
                  ),
                  Positioned(
                    right: -2,
                    bottom: -2,
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                          color: _C.deep,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2)),
                      child: const Icon(Icons.photo_camera_outlined,
                          size: 14, color: Colors.white),
                    ),
                  ),
                ]),
              ),
            ),
            const Spacer(),
            FilledButton.icon(
              onPressed: _editProfil,
              icon: const Icon(Icons.edit_outlined, size: 16),
              label: const Text('Edit Profil'),
              style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: _C.ink,
                  elevation: 0,
                  textStyle: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w800),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12))),
            ),
          ]),
          const SizedBox(height: 14),
          Row(children: [
            Flexible(
              child: Text(_nama,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: _C.ink)),
            ),
            const SizedBox(width: 10),
            GestureDetector(
              onTap: () => _push(const MembershipPage()),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                    color: _C.lavender, borderRadius: BorderRadius.circular(14)),
                child: const Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.circle, size: 5, color: _C.indigo),
                  SizedBox(width: 8),
                  Text('Gold Member',
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: _C.indigo)),
                ]),
              ),
            ),
          ]),
          const SizedBox(height: 4),
          Text('@$_username • ID: $_idUser',
              style: const TextStyle(fontSize: 12.5, color: _C.muted)),
          const SizedBox(height: 14),
          GestureDetector(
            onTap: () => _push(const MembershipPage()),
            child: Container(
              padding: const EdgeInsets.fromLTRB(10, 10, 14, 10),
              decoration: BoxDecoration(
                  color: Colors.white, borderRadius: BorderRadius.circular(14)),
              child: Row(children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: const BoxDecoration(
                      color: _C.lavender, shape: BoxShape.circle),
                  child: const Icon(Icons.star, size: 17, color: _C.indigo),
                ),
                const SizedBox(width: 10),
                Text(_num(_poin),
                    style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                        color: _C.ink)),
                const SizedBox(width: 8),
                const Text('Billiardz Pts',
                    style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: _C.muted)),
                const Spacer(),
                const Text('Tukar Hadiah',
                    style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: _C.indigo)),
                const SizedBox(width: 4),
                const Icon(Icons.chevron_right, size: 18, color: _C.indigo),
              ]),
            ),
          ),
        ]),
      );

  // ---------- Pay & voucher ----------
  Widget _kartuMini(String label, IconData ikon, String nilai, Widget tombol) =>
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
            color: _C.panel, borderRadius: BorderRadius.circular(20)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(
              child: Text(label,
                  style: const TextStyle(
                      fontSize: 10.5,
                      letterSpacing: .8,
                      fontWeight: FontWeight.w800,
                      color: _C.muted)),
            ),
            Icon(ikon, size: 18, color: _C.deep),
          ]),
          const SizedBox(height: 14),
          Text(nilai,
              style: const TextStyle(
                  fontSize: 21, fontWeight: FontWeight.w800, color: _C.ink)),
          const SizedBox(height: 14),
          tombol,
        ]),
      );

  Widget _kartuPay() => _kartuMini(
        'BILLIARDZ PAY',
        Icons.account_balance_wallet_outlined,
        'Rp ${_num(_saldo)}',
        SizedBox(
          width: double.infinity,
          height: 42,
          child: FilledButton.icon(
            onPressed: _topUp,
            icon: const Icon(Icons.add_circle_outline, size: 18),
            label: const Text('Top Up'),
            style: FilledButton.styleFrom(
                backgroundColor: _C.deep,
                padding: EdgeInsets.zero,
                textStyle:
                    const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10))),
          ),
        ),
      );

  Widget _kartuVoucher() => _kartuMini(
        'VOUCHER SAYA',
        Icons.confirmation_number_outlined,
        '$_kupon Aktif',
        SizedBox(
          width: double.infinity,
          height: 42,
          child: FilledButton.icon(
            onPressed: _voucher,
            icon: const Icon(Icons.card_giftcard, size: 17),
            label: const Text('Gunakan'),
            style: FilledButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: _C.ink,
                elevation: 0,
                padding: EdgeInsets.zero,
                textStyle:
                    const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10))),
          ),
        ),
      );

  // ---------- Statistik ----------
  Widget _statistik() {
    Widget stat(String v, String l, Color c) => Expanded(
          child: GestureDetector(
            onTap: () => _snack('$l: $v'),
            child: Column(children: [
              Text(v,
                  style: TextStyle(
                      fontSize: 22, fontWeight: FontWeight.w800, color: c)),
              const SizedBox(height: 4),
              Text(l,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 11.5, color: _C.muted)),
            ]),
          ),
        );

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              const Expanded(
                child: Text('Statistik Cueist',
                    style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: _C.ink)),
              ),
              Text(_musim,
                  style: const TextStyle(
                      fontSize: 10.5,
                      letterSpacing: .4,
                      fontWeight: FontWeight.w800,
                      color: _C.muted)),
            ]),
      ),
      const SizedBox(height: 10),
      Container(
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 8),
        decoration: BoxDecoration(
            color: _C.panel, borderRadius: BorderRadius.circular(18)),
        child: Row(children: [
          stat('48', 'Total Main', _C.ink),
          stat('72%', 'Win Rate', _C.blue),
          stat('7', 'High Run', _C.ink),
          stat('#4', 'Senayan', _C.indigo),
        ]),
      ),
    ]);
  }

  // ---------- Stick pribadi ----------
  Widget _gear() => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
            color: _C.panel, borderRadius: BorderRadius.circular(20)),
        child: Column(children: [
          Row(children: [
            const Icon(Icons.straighten, size: 20, color: _C.indigo),
            const SizedBox(width: 8),
            const Expanded(
              child: Text('Stick Pribadi & Perlengkapan',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                      color: _C.ink)),
            ),
            GestureDetector(
              onTap: _ubahGear,
              child: const Text('Ubah Gear',
                  style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: _C.indigo)),
            ),
          ]),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
                color: Colors.white, borderRadius: BorderRadius.circular(12)),
            child: Row(children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                    color: _C.lavender, borderRadius: BorderRadius.circular(8)),
                child: const Icon(Icons.straighten, size: 18, color: _C.indigo),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(_stick,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: _C.ink)),
                  const Text('Primary Playing Cue',
                      style: TextStyle(fontSize: 12, color: _C.muted)),
                ]),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                    color: _C.lavender, borderRadius: BorderRadius.circular(8)),
                child: const Text('Utama',
                    style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        color: _C.indigo)),
              ),
            ]),
          ),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(child: _gearKecil(Icons.edit_outlined, _chalk, 'Chalk')),
            const SizedBox(width: 8),
            Expanded(
                child: _gearKecil(Icons.radio_button_unchecked, _tip, 'Tip Leather')),
          ]),
        ]),
      );

  Widget _gearKecil(IconData i, String judul, String sub) => Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
            color: Colors.white, borderRadius: BorderRadius.circular(12)),
        child: Row(children: [
          Icon(i, size: 16, color: _C.ink),
          const SizedBox(width: 8),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(judul,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: _C.ink)),
              Text(sub, style: const TextStyle(fontSize: 12, color: _C.muted)),
            ]),
          ),
        ]),
      );

  // ---------- Menu ----------
  Widget _label(String t) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
        child: Text(t,
            style: const TextStyle(
                fontSize: 10.5,
                letterSpacing: 1,
                fontWeight: FontWeight.w800,
                color: _C.muted)),
      );

  Widget _grup(List<Widget> items) => Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
            color: _C.panel, borderRadius: BorderRadius.circular(18)),
        child: Column(children: items),
      );

  Widget _menu(IconData ikon, String judul,
      {String? sub,
      bool subBiru = false,
      Widget? trailing,
      required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
                color: Colors.white, borderRadius: BorderRadius.circular(12)),
            child: Icon(ikon, size: 20, color: _C.indigo),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(judul,
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w600, color: _C.ink)),
              if (sub != null) ...[
                const SizedBox(height: 2),
                Text(sub,
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: subBiru ? FontWeight.w600 : FontWeight.w400,
                        color: subBiru ? _C.blue : _C.muted)),
              ],
            ]),
          ),
          trailing ?? const Icon(Icons.chevron_right, color: _C.muted),
        ]),
      ),
    );
  }
}