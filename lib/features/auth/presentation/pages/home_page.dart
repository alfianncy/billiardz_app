import 'package:flutter/material.dart';
import 'meja_images.dart'; // fungsi fotoMeja() — file ini harus satu folder
import 'booking_page.dart';
import 'history_page.dart';
import 'membership_page.dart';
import 'profile_page.dart';

// ============================================================
//  WARNA
// ============================================================
class _C {
  static const blue = Color(0xFF1B1FD8);
  static const navy = Color(0xFF0F1B4D);
  static const bg = Color(0xFFF4F5FB);
  static const line = Color(0xFFE3E6F2);
  static const muted = Color(0xFF6B7194);
  static const soon = Color(0xFF9AA3E8);
  static const busy = Color(0xFFB8BCCB);
  static const warn = Color(0xFFC62828);
}

// ============================================================
//  DATA (dummy — nanti bisa diganti data dari API)
// ============================================================
enum _Status { free, soon, busy }

class _Meja {
  final String id, nama, lokasi, kategori, zona, ukuran, catatan;
  final int tarif;
  final _Status status;
  final List<String> fasilitas, fotos;
  const _Meja(this.id, this.nama, this.lokasi, this.kategori, this.zona,
      this.ukuran, this.tarif, this.status, this.catatan, this.fasilitas,
      this.fotos);
}

const _semuaMeja = [
  _Meja('VIP 01', 'Rasson Ox 9ft', 'Private Room A', 'VIP', 'vip', '9ft Pro',
      85000, _Status.free, 'Siap main',
      ['Soundproof', 'Karaoke', 'Private AC'],
      ['assets/images/meja_vip.png', 'assets/images/meja_maroon.jpg']),
  _Meja('VIP 05', 'Aramith Royal 9ft', 'Private Room B', 'VIP', 'vip',
      '9ft Pro', 90000, _Status.free, 'Siap main',
      ['Soundproof', 'Smart TV', 'Private AC'],
      ['assets/images/meja_maroon.jpg', 'assets/images/meja_vip.png']),
  _Meja('VIP 06', 'Predator Black 9ft', 'Private Room C', 'VIP', 'vip',
      '9ft Pro', 95000, _Status.free, 'Siap main',
      ['Lampu biru', 'Mini bar', 'Private AC'],
      ['assets/images/meja_dark_lounge.jpg', 'assets/images/meja_maroon.jpg']),
  _Meja('VIP 07', 'Rasson Elite 9ft', 'Private Room D', 'VIP', 'vip',
      '9ft Pro', 85000, _Status.busy, 'Sedang dipakai',
      ['Soundproof', 'Karaoke'],
      ['assets/images/meja_vip.png', 'assets/images/meja_dark_lounge.jpg']),
  _Meja('T-02', 'Brunswick Gold Crown', 'Main Hall Center', 'Reguler', 'main',
      '9ft Classic', 60000, _Status.free, 'Lampu siap nyala',
      ['Simonis 860 Blue', 'Scoreboard LED'],
      ['assets/images/meja_reguler.png', 'assets/images/meja_bar_pinball.jpg']),
  _Meja('T-03', 'Diamond Pro-Am', 'Arena Barat', 'Reguler', 'main', '9ft Pro',
      55000, _Status.soon, 'Selesai 20.30 WIB (~18 mnt)',
      ['Simonis 760', 'Sofa samping'],
      ['assets/images/meja_lounge.png', 'assets/images/meja_dark_lounge.jpg']),
  _Meja('SNK-04', 'Star Tournament', 'Ruang Snooker', 'Snooker', 'main',
      '12ft Star', 110000, _Status.free, 'Heated slate aktif',
      ['Strachan 6811', 'Extension cues'],
      ['assets/images/meja_snooker.png', 'assets/images/meja_brick.jpg']),
  _Meja('T-08', 'Predator Arena 9ft', 'Main Hall Timur', 'Reguler', 'main',
      '9ft Classic', 58000, _Status.free, 'Pendant lamp on',
      ['Simonis 860', 'Bar terdekat'],
      ['assets/images/meja_bar_pinball.jpg', 'assets/images/meja_reguler.png']),
  _Meja('T-09', 'Rasson Classic', 'Main Hall Barat', 'Reguler', 'main',
      '9ft Classic', 55000, _Status.busy, 'Sedang dipakai',
      ['Simonis 760', 'Sofa samping'],
      ['assets/images/meja_brick.jpg', 'assets/images/meja_lounge.png']),
];

const _cabang = [
  ('Senayan Arena Lt. 3', 'Fairground SCBD Lot 14, Gelora, Jakarta Pusat'),
  ('Kemang Lounge', 'Jl. Kemang Raya No. 21, Jakarta Selatan'),
  ('Kelapa Gading Hall', 'Boulevard Raya Blok A, Jakarta Utara'),
];

String _rp(int v) =>
    'Rp ${v.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]}.')}';

Color _statusColor(_Status s) => switch (s) {
      _Status.free => _C.blue,
      _Status.soon => _C.soon,
      _Status.busy => _C.busy,
    };

// ============================================================
//  HALAMAN UTAMA (kerangka + bottom navigation)
// ============================================================
class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _tab = 0;

  // --- state beranda ---
  String _selectedId = 'VIP 01';
  int _day = 0, _slot = 0, _durasi = 2, _cabangIdx = 0;
  String _filter = 'Semua', _query = '';
  bool _grid = false;
  final _searchC = TextEditingController();
  final _keys = <String, GlobalKey>{};

  static const _days = [
    ('Hari ini', '24 Okt', '10 Meja'),
    ('Besok', '25 Okt', '14 Meja'),
    ('Lusa', '26 Okt', '12 Meja'),
  ];
  static const _slots = ['19.30', '20.00', '21.00', '22.00'];
  static const _filters = ['Semua', 'VIP', 'Reguler', 'Snooker'];

  @override
  void dispose() {
    _searchC.dispose();
    super.dispose();
  }

  _Meja get _terpilih => _semuaMeja.firstWhere((m) => m.id == _selectedId,
      orElse: () => _semuaMeja.first);

  int _count(String f) => f == 'Semua'
      ? _semuaMeja.length
      : _semuaMeja.where((m) => m.kategori == f).length;

  List<_Meja> get _tampil => _semuaMeja.where((m) {
        final okF = _filter == 'Semua' || m.kategori == _filter;
        final q = _query.toLowerCase();
        final okQ = q.isEmpty ||
            m.id.toLowerCase().contains(q) ||
            m.nama.toLowerCase().contains(q) ||
            m.lokasi.toLowerCase().contains(q) ||
            m.kategori.toLowerCase().contains(q);
        return okF && okQ;
      }).toList();

  void _snack(String t) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(t),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ));
  }

  void _pilih(_Meja m, {bool scroll = false}) {
    if (m.status == _Status.busy) {
      _snack('${m.id} sedang terisi. Pilih meja lain.');
      return;
    }
    if (m.status == _Status.soon) {
      _snack('${m.id} masuk antrean — ${m.catatan}');
    }
    setState(() {
      _selectedId = m.id;
      if (scroll) {
        _filter = 'Semua';
        _query = '';
        _searchC.clear();
      }
    });
    if (scroll) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final c = _keys[m.id]?.currentContext;
        if (c != null) {
          Scrollable.ensureVisible(c,
              duration: const Duration(milliseconds: 350),
              alignment: 0.1,
              curve: Curves.easeOut);
        }
      });
    }
  }

  // ---------- aksi-aksi ----------
  void _gantiCabang() {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (_) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Align(
                alignment: Alignment.centerLeft,
                child: Text('Pilih cabang',
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: _C.navy))),
          ),
          for (var i = 0; i < _cabang.length; i++)
            ListTile(
              leading: Icon(Icons.storefront_outlined,
                  color: i == _cabangIdx ? _C.blue : _C.muted),
              title: Text(_cabang[i].$1,
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text(_cabang[i].$2),
              trailing: i == _cabangIdx
                  ? const Icon(Icons.check_circle, color: _C.blue)
                  : null,
              onTap: () {
                setState(() => _cabangIdx = i);
                Navigator.pop(context);
                _snack('Cabang diganti ke ${_cabang[i].$1}');
              },
            ),
          const SizedBox(height: 8),
        ]),
      ),
    );
  }

  void _notifikasi() {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (_) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: const [
          Padding(
            padding: EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Align(
                alignment: Alignment.centerLeft,
                child: Text('Notifikasi',
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: _C.navy))),
          ),
          ListTile(
              leading: Icon(Icons.schedule, color: _C.blue),
              title: Text('Sesi Meja 03 selesai 20.30'),
              subtitle: Text('Kamu bisa antre untuk sesi berikutnya')),
          ListTile(
              leading: Icon(Icons.local_offer_outlined, color: _C.blue),
              title: Text('Promo Welcome Mocktail'),
              subtitle: Text('Booking 2+ jam dapat free snack lounge')),
          SizedBox(height: 8),
        ]),
      ),
    );
  }

  void _promo() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Free Welcome Mocktail'),
        content: const Text(
            'Booking sesi 2 jam atau lebih dan dapatkan free snack lounge. '
            'Berlaku untuk semua meja pada hari ini.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Tutup')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: _C.blue),
            onPressed: () {
              setState(() => _durasi = 2);
              Navigator.pop(context);
              _snack('Durasi diatur 2 jam untuk klaim promo');
            },
            child: const Text('Klaim promo'),
          ),
        ],
      ),
    );
  }

  void _galeri(_Meja m) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: AspectRatio(
              aspectRatio: 4 / 3,
              child: PageView.builder(
                itemCount: m.fotos.length,
                itemBuilder: (_, k) => fotoMeja(m.fotos[k]),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text('${m.id} · ${m.nama}',
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.w700)),
          const Text('Geser untuk melihat foto lain',
              style: TextStyle(color: Colors.white70, fontSize: 12)),
        ]),
      ),
    );
  }

  void _lanjut() {
    final m = _terpilih;
    var durasi = _durasi;
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Row(children: [
                ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: fotoMeja(m.fotos.first, width: 64, height: 64)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${m.id} · ${m.nama}',
                            style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: _C.navy)),
                        Text(
                            '${_days[_day].$1}, ${_days[_day].$2} · mulai ${_slots[_slot]} WIB',
                            style: const TextStyle(
                                fontSize: 12, color: _C.muted)),
                      ]),
                ),
              ]),
              const SizedBox(height: 18),
              Row(children: [
                const Text('Durasi main',
                    style: TextStyle(
                        fontWeight: FontWeight.w700, color: _C.navy)),
                const Spacer(),
                IconButton.outlined(
                    onPressed: durasi > 1 ? () => setS(() => durasi--) : null,
                    icon: const Icon(Icons.remove)),
                SizedBox(
                    width: 64,
                    child: Text('$durasi jam',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontWeight: FontWeight.w800, fontSize: 16))),
                IconButton.outlined(
                    onPressed: durasi < 6 ? () => setS(() => durasi++) : null,
                    icon: const Icon(Icons.add)),
              ]),
              const Divider(height: 28),
              Row(children: [
                const Text('Total', style: TextStyle(color: _C.muted)),
                const Spacer(),
                Text(_rp(m.tarif * durasi),
                    style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: _C.navy)),
              ]),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                      backgroundColor: _C.blue,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12))),
                  onPressed: () {
                    setState(() => _durasi = durasi);
                    Navigator.pop(ctx);
                    // TODO: pindah ke halaman pembayaran kamu, contoh:
                    // Navigator.push(context, MaterialPageRoute(
                    //   builder: (_) => PembayaranPage(meja: m.id, durasi: durasi)));
                    _snack('Booking ${m.id} · $durasi jam — lanjut ke pembayaran');
                  },
                  child: const Text('Konfirmasi & bayar'),
                ),
              ),
            ]),
          ),
        ),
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
      body: SafeArea(
        child: IndexedStack(index: _tab, children: [
          _beranda(),
          // ⬇ Ganti placeholder di bawah dengan halaman kamu yang sudah ada:
          //   const BookingPage(), const MembershipPage(),
          //   const HistoryPage(), halaman profil.
          const BookingPage(),
          const MembershipPage(),
          const HistoryPage(),
          const ProfilePage(),
        ]),
      ),
      bottomNavigationBar: Column(mainAxisSize: MainAxisSize.min, children: [
        if (_tab == 0) _bottomBar(),
        NavigationBar(
          selectedIndex: _tab,
          backgroundColor: Colors.white,
          indicatorColor: const Color(0xFFE4E5FB),
          height: 66,
          onDestinationSelected: (i) => setState(() => _tab = i),
          destinations: const [
            NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home, color: _C.blue),
                label: 'Home'),
            NavigationDestination(
                icon: Icon(Icons.event_available_outlined),
                selectedIcon: Icon(Icons.event_available, color: _C.blue),
                label: 'Booking'),
            NavigationDestination(
                icon: Icon(Icons.workspace_premium_outlined),
                selectedIcon: Icon(Icons.workspace_premium, color: _C.blue),
                label: 'Member'),
            NavigationDestination(
                icon: Icon(Icons.receipt_long_outlined),
                selectedIcon: Icon(Icons.receipt_long, color: _C.blue),
                label: 'Riwayat'),
            NavigationDestination(
                icon: Icon(Icons.person_outline),
                selectedIcon: Icon(Icons.person, color: _C.blue),
                label: 'Profil'),
          ],
        ),
      ]),
    );
  }

  // ---------- Tab Beranda ----------
  Widget _beranda() {
    final list = _tampil;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        _topBar(),
        const SizedBox(height: 14),
        _outletCard(),
        const SizedBox(height: 14),
        _searchBar(),
        const SizedBox(height: 20),
        _judul('Jadwal sesi main', trailing: 'WIB (Jakarta)'),
        const SizedBox(height: 10),
        _dayStrip(),
        const SizedBox(height: 10),
        _slotRow(),
        const SizedBox(height: 20),
        _filterRow(),
        const SizedBox(height: 16),
        _denah(),
        const SizedBox(height: 22),
        _judul('Daftar meja unggulan', trailing: 'Tersedia sekarang'),
        const SizedBox(height: 12),
        if (list.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 40),
            child: Center(
                child: Text('Meja tidak ditemukan',
                    style: TextStyle(color: _C.muted))),
          )
        else if (_grid)
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: list.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.74),
            itemBuilder: (_, i) => _gridCard(list[i]),
          )
        else
          for (final m in list) ...[
            KeyedSubtree(
                key: _keys.putIfAbsent(m.id, () => GlobalKey()),
                child: _listCard(m)),
            const SizedBox(height: 14),
          ],
        const SizedBox(height: 6),
        _promoBanner(),
      ],
    );
  }

  Widget _judul(String t, {String? trailing}) => Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(t,
              style: const TextStyle(
                  fontSize: 17, fontWeight: FontWeight.w800, color: _C.navy)),
          if (trailing != null)
            Text(trailing,
                style: const TextStyle(fontSize: 12, color: _C.muted)),
        ],
      );

  Widget _topBar() => Row(children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
              color: _C.navy, borderRadius: BorderRadius.circular(10)),
          child: const Icon(Icons.sports_bar_outlined,
              color: Colors.white, size: 20),
        ),
        const SizedBox(width: 10),
        const Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('BILLIARDZ',
                style: TextStyle(
                    fontSize: 11,
                    letterSpacing: 1.4,
                    fontWeight: FontWeight.w700,
                    color: _C.blue)),
            Text('Booking meja',
                style: TextStyle(
                    fontSize: 20, fontWeight: FontWeight.w800, color: _C.navy)),
          ]),
        ),
        IconButton(
            onPressed: _notifikasi,
            icon: const Icon(Icons.notifications_none_rounded, color: _C.navy)),
        GestureDetector(
          onTap: () => setState(() => _tab = 4),
          child: const CircleAvatar(
              radius: 18,
              backgroundColor: _C.blue,
              child: Icon(Icons.person, size: 20, color: Colors.white)),
        ),
      ]);

  Widget _outletCard() {
    final free = _semuaMeja.where((m) => m.status == _Status.free).length;
    final soon = _semuaMeja.where((m) => m.status == _Status.soon).length;
    final busy = _semuaMeja.where((m) => m.status == _Status.busy).length;
    final total = _semuaMeja.length;
    final pct = (free / total * 100).round();
    final c = _cabang[_cabangIdx];
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: _C.navy, borderRadius: BorderRadius.circular(20)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.storefront_outlined, size: 16, color: Colors.white70),
          const SizedBox(width: 6),
          const Text('Outlet aktif',
              style: TextStyle(fontSize: 12, color: Colors.white70)),
          const Spacer(),
          TextButton.icon(
            onPressed: _gantiCabang,
            icon: const Icon(Icons.keyboard_arrow_down, size: 18),
            label: const Text('Ganti cabang', style: TextStyle(fontSize: 12)),
            style: TextButton.styleFrom(
                foregroundColor: Colors.white,
                backgroundColor: Colors.white12,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                minimumSize: const Size(0, 30)),
          ),
        ]),
        const SizedBox(height: 10),
        Text(c.$1,
            style: const TextStyle(
                fontSize: 22, fontWeight: FontWeight.w800, color: Colors.white)),
        const SizedBox(height: 4),
        Text(c.$2,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12, color: Colors.white70)),
        const SizedBox(height: 16),
        Row(children: [
          Text('$free dari $total meja kosong',
              style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.white)),
          const Spacer(),
          Text('$pct% siap main',
              style: TextStyle(fontSize: 12, color: Colors.blue.shade200)),
        ]),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
              value: free / total,
              minHeight: 6,
              backgroundColor: Colors.white24,
              color: const Color(0xFF6C74FF)),
        ),
        const SizedBox(height: 8),
        Text('$free tersedia  ·  $soon hampir selesai  ·  $busy terpakai',
            style: const TextStyle(fontSize: 11, color: Colors.white60)),
      ]),
    );
  }

  Widget _searchBar() => TextField(
        controller: _searchC,
        onChanged: (v) => setState(() => _query = v.trim()),
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: 'Cari meja (cth. Meja 01, VIP, Snooker)',
          hintStyle: const TextStyle(fontSize: 13, color: _C.muted),
          prefixIcon: const Icon(Icons.search, color: _C.muted),
          suffixIcon: _query.isEmpty
              ? null
              : IconButton(
                  icon: const Icon(Icons.close, size: 18),
                  onPressed: () {
                    _searchC.clear();
                    setState(() => _query = '');
                  }),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: _C.line)),
          enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: _C.line)),
          focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: _C.blue, width: 1.5)),
        ),
      );

  Widget _dayStrip() => Row(
        children: List.generate(_days.length, (i) {
          final on = i == _day;
          return Expanded(
            child: Padding(
              padding: EdgeInsets.only(right: i == _days.length - 1 ? 0 : 8),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => setState(() => _day = i),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: on ? _C.blue : Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: on ? _C.blue : _C.line),
                  ),
                  child: Column(children: [
                    Text(_days[i].$1,
                        style: TextStyle(
                            fontSize: 12,
                            color: on ? Colors.white70 : _C.muted)),
                    const SizedBox(height: 2),
                    Text(_days[i].$2,
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: on ? Colors.white : _C.navy)),
                    const SizedBox(height: 2),
                    Text(_days[i].$3,
                        style: TextStyle(
                            fontSize: 11,
                            color: on ? Colors.white70 : _C.muted)),
                  ]),
                ),
              ),
            ),
          );
        }),
      );

  Widget _slotRow() => SizedBox(
        height: 38,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: _slots.length,
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (_, i) {
            final on = i == _slot;
            return ChoiceChip(
              avatar: i == 0
                  ? Icon(Icons.bolt,
                      size: 16, color: on ? Colors.white : _C.blue)
                  : null,
              label: Text(i == 0 ? 'Main sekarang ${_slots[i]}' : '${_slots[i]} WIB'),
              selected: on,
              showCheckmark: false,
              onSelected: (_) => setState(() => _slot = i),
              selectedColor: _C.navy,
              backgroundColor: Colors.white,
              side: BorderSide(color: on ? _C.navy : _C.line),
              labelStyle: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: on ? Colors.white : _C.navy),
            );
          },
        ),
      );

  Widget _filterRow() => Row(children: [
        Expanded(
          child: SizedBox(
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _filters.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final f = _filters[i];
                final on = f == _filter;
                return GestureDetector(
                  onTap: () => setState(() => _filter = f),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: on ? _C.blue : Colors.transparent,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: on ? _C.blue : _C.line),
                    ),
                    child: Text('$f (${_count(f)})',
                        style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: on ? Colors.white : _C.muted)),
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: _C.line)),
          child: Row(children: [
            _toggle(Icons.view_agenda_outlined, !_grid, () => setState(() => _grid = false)),
            _toggle(Icons.grid_view_rounded, _grid, () => setState(() => _grid = true)),
          ]),
        ),
      ]);

  Widget _toggle(IconData i, bool on, VoidCallback t) => GestureDetector(
        onTap: t,
        child: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
              color: on ? const Color(0xFFE4E5FB) : Colors.transparent,
              borderRadius: BorderRadius.circular(8)),
          child: Icon(i, size: 18, color: on ? _C.blue : _C.muted),
        ),
      );

  // ---------- Denah ----------
  Widget _denah() {
    Widget zona(String label, String zonaKey, {String? info}) {
      final items = _semuaMeja.where((m) => m.zona == zonaKey).toList();
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Text(label, style: const TextStyle(fontSize: 12, color: _C.muted)),
          const Spacer(),
          if (info != null)
            Text(info,
                style: const TextStyle(
                    fontSize: 11, color: _C.blue, fontWeight: FontWeight.w600)),
        ]),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final m in items) _tile(m),
        ]),
      ]);
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _C.line),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Row(children: [
          Icon(Icons.map_outlined, size: 18, color: _C.blue),
          SizedBox(width: 8),
          Text('Denah arena mini (live)',
              style: TextStyle(
                  fontSize: 14, fontWeight: FontWeight.w800, color: _C.navy)),
          Spacer(),
          Text('Tap meja', style: TextStyle(fontSize: 11, color: _C.blue)),
        ]),
        const SizedBox(height: 14),
        zona('VIP Private Suites', 'vip'),
        const SizedBox(height: 14),
        zona('Main Open Hall & Snooker', 'main', info: 'Pendant lamp on'),
        const SizedBox(height: 14),
        const Wrap(spacing: 14, runSpacing: 6, children: [
          _Legend(_C.blue, 'Terpilih / siap main'),
          _Legend(_C.soon, 'Antre (<20m)'),
          _Legend(_C.busy, 'Terisi'),
        ]),
      ]),
    );
  }

  Widget _tile(_Meja m) {
    final on = m.id == _selectedId;
    final busy = m.status == _Status.busy;
    return GestureDetector(
      onTap: () => _pilih(m, scroll: true),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        width: 60,
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: on ? _C.blue : (busy ? const Color(0xFFEDEEF3) : _C.bg),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(children: [
          Text(m.id,
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: on
                      ? Colors.white
                      : (busy ? _C.muted : _C.navy))),
          const SizedBox(height: 4),
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: on ? Colors.white : _statusColor(m.status)),
          ),
        ]),
      ),
    );
  }

  // ---------- Kartu meja (list) ----------
  Widget _listCard(_Meja m) {
    final on = m.id == _selectedId;
    final soon = m.status == _Status.soon;
    final busy = m.status == _Status.busy;
    return GestureDetector(
      onTap: () => _pilih(m),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: on ? _C.blue : _C.line, width: on ? 2 : 1),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Stack(children: [
            AspectRatio(
              aspectRatio: 16 / 9,
              child: _Carousel(fotos: m.fotos, onTap: () => _galeri(m)),
            ),
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, Colors.black.withOpacity(.45)],
                      stops: const [.55, 1],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(left: 12, top: 12, child: _Pill(m.kategori, _C.navy)),
            Positioned(
              right: 12,
              top: 12,
              child: _Pill(
                  busy ? 'Terisi' : (soon ? 'Segera selesai' : 'Tersedia'),
                  busy ? _C.muted : (soon ? _C.warn : _C.blue)),
            ),
            Positioned(
              left: 12,
              bottom: 10,
              child: Text(m.ukuran,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w700)),
            ),
          ]),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${m.id} · ${m.nama}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: _C.navy)),
              const SizedBox(height: 2),
              Text('${m.lokasi}  ·  ${m.catatan}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      fontSize: 12, color: soon ? _C.warn : _C.muted)),
              const SizedBox(height: 10),
              Wrap(spacing: 6, runSpacing: 6, children: [
                for (final f in m.fasilitas)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    decoration: BoxDecoration(
                        color: _C.bg, borderRadius: BorderRadius.circular(8)),
                    child: Text(f,
                        style: const TextStyle(fontSize: 11, color: _C.muted)),
                  ),
              ]),
              const SizedBox(height: 14),
              Row(children: [
                Expanded(
                  child: Text.rich(TextSpan(children: [
                    TextSpan(
                        text: _rp(m.tarif),
                        style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: _C.navy)),
                    const TextSpan(
                        text: ' /jam',
                        style: TextStyle(fontSize: 12, color: _C.muted)),
                  ])),
                ),
                FilledButton(
                  onPressed: () => _pilih(m),
                  style: FilledButton.styleFrom(
                    backgroundColor: on ? _C.blue : _C.bg,
                    foregroundColor: on ? Colors.white : _C.navy,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text(on
                      ? 'Terpilih'
                      : busy
                          ? 'Terisi'
                          : soon
                              ? 'Antre'
                              : 'Pilih meja'),
                ),
              ]),
            ]),
          ),
        ]),
      ),
    );
  }

  // ---------- Kartu meja (grid) ----------
  Widget _gridCard(_Meja m) {
    final on = m.id == _selectedId;
    return GestureDetector(
      onTap: () => _pilih(m),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: on ? _C.blue : _C.line, width: on ? 2 : 1),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: Stack(fit: StackFit.expand, children: [
              fotoMeja(m.fotos.first),
              Positioned(
                  left: 8,
                  top: 8,
                  child: _Pill(m.id, _statusColor(m.status))),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(m.nama,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: _C.navy)),
              Text(m.lokasi,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 11, color: _C.muted)),
              const SizedBox(height: 6),
              Text('${_rp(m.tarif)}/jam',
                  style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: _C.blue)),
            ]),
          ),
        ]),
      ),
    );
  }

  Widget _promoBanner() => InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: _promo,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
              color: const Color(0xFFE9EAFB),
              borderRadius: BorderRadius.circular(16)),
          child: Row(children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                  color: Colors.white, borderRadius: BorderRadius.circular(12)),
              child: const Icon(Icons.local_bar_outlined, color: _C.blue),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Free Welcome Mocktail',
                    style: TextStyle(
                        fontWeight: FontWeight.w800, color: _C.navy)),
                Text('Sesi booking 2+ jam dapat free snack lounge',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: _C.muted)),
              ]),
            ),
            const Icon(Icons.chevron_right, color: _C.muted),
          ]),
        ),
      );

  // ---------- Bar pilihan di bawah ----------
  Widget _bottomBar() {
    final m = _terpilih;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: _C.line)),
      ),
      child: Row(children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: fotoMeja(m.fotos.first, width: 46, height: 46),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('${m.id} · ${m.nama}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: _C.navy)),
                Text(
                    'Mulai ${_slots[_slot]} WIB · $_durasi jam · ${_rp(m.tarif * _durasi)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12, color: _C.muted)),
              ]),
        ),
        FilledButton(
          onPressed: _lanjut,
          style: FilledButton.styleFrom(
              backgroundColor: _C.blue,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12))),
          child: const Row(mainAxisSize: MainAxisSize.min, children: [
            Text('Lanjut'),
            SizedBox(width: 6),
            Icon(Icons.arrow_forward, size: 18),
          ]),
        ),
      ]),
    );
  }
}

// ============================================================
//  WIDGET KECIL
// ============================================================
class _Legend extends StatelessWidget {
  final Color c;
  final String t;
  const _Legend(this.c, this.t);
  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: c, shape: BoxShape.circle)),
        const SizedBox(width: 5),
        Text(t, style: const TextStyle(fontSize: 11, color: _C.muted)),
      ]);
}

class _Pill extends StatelessWidget {
  final String t;
  final Color c;
  const _Pill(this.t, this.c);
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration:
            BoxDecoration(color: c, borderRadius: BorderRadius.circular(20)),
        child: Text(t,
            style: const TextStyle(
                color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
      );
}

class _Carousel extends StatefulWidget {
  final List<String> fotos;
  final VoidCallback onTap;
  const _Carousel({required this.fotos, required this.onTap});
  @override
  State<_Carousel> createState() => _CarouselState();
}

class _CarouselState extends State<_Carousel> {
  int _i = 0;
  @override
  Widget build(BuildContext context) => Stack(fit: StackFit.expand, children: [
        GestureDetector(
          onTap: widget.onTap,
          child: PageView.builder(
            itemCount: widget.fotos.length,
            onPageChanged: (v) => setState(() => _i = v),
            itemBuilder: (_, k) => fotoMeja(widget.fotos[k]),
          ),
        ),
        if (widget.fotos.length > 1)
          Positioned(
            right: 12,
            bottom: 12,
            child: IgnorePointer(
              child: Row(children: [
                for (var k = 0; k < widget.fotos.length; k++)
                  Container(
                    width: k == _i ? 16 : 6,
                    height: 6,
                    margin: const EdgeInsets.only(left: 4),
                    decoration: BoxDecoration(
                      color: k == _i ? Colors.white : Colors.white54,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
              ]),
            ),
          ),
      ]);
}