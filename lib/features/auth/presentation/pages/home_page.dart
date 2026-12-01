import 'package:flutter/material.dart';
import 'meja_images.dart';

// ---------- Warna (samakan dengan AppTheme kamu jika sudah ada) ----------
class _C {
  static const blue = Color(0xFF1B1FD8);
  static const navy = Color(0xFF0F1B4D);
  static const bg = Color(0xFFF4F5FB);
  static const card = Colors.white;
  static const line = Color(0xFFE3E6F2);
  static const muted = Color(0xFF6B7194);
  static const free = Color(0xFF1B1FD8);
  static const soon = Color(0xFF9AA3E8);
  static const busy = Color(0xFFB8BCCB);
  static const warn = Color(0xFFC62828);
}

enum _Status { free, soon, busy }

class _Meja {
  final String id, nama, lokasi, kategori, ukuran, catatan;
  final List<String> fotos;
  final int tarif;
  final _Status status;
  final List<String> fasilitas;
  const _Meja(this.id, this.nama, this.lokasi, this.kategori, this.fotos,
      this.ukuran, this.tarif, this.status, this.catatan, this.fasilitas);
}

const _daftarMeja = [
  _Meja('VIP 01', 'Rasson Ox 9ft', 'Private Room A', 'VIP',
      ['assets/images/meja_vip.png', 'assets/images/meja_maroon.jpg'], '9ft Pro', 85000, _Status.free,
      'Siap main', ['Soundproof', 'Karaoke', 'Private AC']),
  _Meja('T-02', 'Brunswick Gold Crown', 'Main Hall Center', 'Reguler',
      ['assets/images/meja_reguler.png', 'assets/images/meja_bar_pinball.jpg'], '9ft Classic', 60000, _Status.free,
      'Lampu siap nyala', ['Simonis 860 Blue', 'Scoreboard LED']),
  _Meja('T-03', 'Diamond Pro-Am', 'Arena Barat', 'Reguler',
      ['assets/images/meja_lounge.png', 'assets/images/meja_dark_lounge.jpg'], '9ft Pro', 55000, _Status.soon,
      'Selesai 20.30 WIB (~18 mnt)', ['Simonis 760', 'Sofa samping']),
  _Meja('SNK-04', 'Star Tournament', 'Ruang Snooker', 'Snooker',
      ['assets/images/meja_snooker.png', 'assets/images/meja_brick.jpg'], '12ft Star', 110000, _Status.free,
      'Heated slate aktif', ['Strachan 6811', 'Extension cues']),
];

String _rp(int v) =>
    'Rp ${v.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]}.')}';

// ---------- Halaman ----------
class BerandaPage extends StatefulWidget {
  const BerandaPage({super.key});
  @override
  State<BerandaPage> createState() => _BerandaPageState();
}

class _BerandaPageState extends State<BerandaPage> {
  String _selectedId = 'VIP 01';
  int _day = 0;
  int _slot = 0;
  String _filter = 'Semua';

  static const _days = [
    ('Hari ini', '24 Okt', '10 Meja'),
    ('Besok', '25 Okt', '14 Meja'),
    ('Lusa', '26 Okt', '12 Meja'),
  ];
  static const _slots = ['Main sekarang 19.30', '20.00', '21.00', '22.00'];
  static const _filters = ['Semua', 'VIP', 'Reguler', 'Snooker'];

  List<_Meja> get _tampil => _filter == 'Semua'
      ? _daftarMeja
      : _daftarMeja.where((m) => m.kategori == _filter).toList();

  _Meja get _terpilih => _daftarMeja.firstWhere(
        (m) => m.id == _selectedId,
        orElse: () => _daftarMeja.first,
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _C.bg,
      body: SafeArea(
        child: Column(children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                const _TopBar(),
                const SizedBox(height: 16),
                _OutletCard(),
                const SizedBox(height: 20),
                _section('Jadwal sesi main'),
                const SizedBox(height: 10),
                _dayStrip(),
                const SizedBox(height: 10),
                _slotRow(),
                const SizedBox(height: 20),
                _filterRow(),
                const SizedBox(height: 16),
                _miniMap(),
                const SizedBox(height: 24),
                _section('Meja tersedia', trailing: '${_tampil.length} meja'),
                const SizedBox(height: 12),
                for (final m in _tampil) ...[
                  _MejaCard(
                    meja: m,
                    selected: m.id == _selectedId,
                    onTap: () => setState(() => _selectedId = m.id),
                  ),
                  const SizedBox(height: 14),
                ],
              ],
            ),
          ),
          _BottomBar(meja: _terpilih, onNext: () {}),
        ]),
      ),
    );
  }

  Widget _section(String t, {String? trailing}) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(t,
              style: const TextStyle(
                  fontSize: 17, fontWeight: FontWeight.w700, color: _C.navy)),
          if (trailing != null)
            Text(trailing,
                style: const TextStyle(fontSize: 12, color: _C.muted)),
        ],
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
                    color: on ? _C.blue : _C.card,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: on ? _C.blue : _C.line),
                  ),
                  child: Column(children: [
                    Text(_days[i].$1,
                        style: TextStyle(
                            fontSize: 12, color: on ? Colors.white70 : _C.muted)),
                    const SizedBox(height: 2),
                    Text(_days[i].$2,
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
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
              label: Text(_slots[i]),
              selected: on,
              showCheckmark: false,
              onSelected: (_) => setState(() => _slot = i),
              selectedColor: _C.navy,
              backgroundColor: _C.card,
              side: BorderSide(color: on ? _C.navy : _C.line),
              labelStyle: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: on ? Colors.white : _C.navy),
            );
          },
        ),
      );

  Widget _filterRow() => SizedBox(
        height: 36,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: _filters.length,
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (_, i) {
            final f = _filters[i];
            final on = f == _filter;
            final n = f == 'Semua'
                ? _daftarMeja.length
                : _daftarMeja.where((m) => m.kategori == f).length;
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
                child: Text('$f ($n)',
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: on ? Colors.white : _C.muted)),
              ),
            );
          },
        ),
      );

  Widget _miniMap() => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: _C.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _C.line),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Row(children: [
            Icon(Icons.map_outlined, size: 18, color: _C.blue),
            SizedBox(width: 8),
            Text('Denah arena',
                style: TextStyle(
                    fontSize: 14, fontWeight: FontWeight.w700, color: _C.navy)),
            Spacer(),
            Text('Ketuk untuk memilih',
                style: TextStyle(fontSize: 11, color: _C.muted)),
          ]),
          const SizedBox(height: 12),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final m in _daftarMeja)
              GestureDetector(
                onTap: () => setState(() => _selectedId = m.id),
                child: Container(
                  width: 62,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: m.id == _selectedId ? _C.blue : _C.bg,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(children: [
                    Text(m.id,
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color:
                                m.id == _selectedId ? Colors.white : _C.navy)),
                    const SizedBox(height: 4),
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: m.id == _selectedId
                              ? Colors.white
                              : switch (m.status) {
                                  _Status.free => _C.free,
                                  _Status.soon => _C.soon,
                                  _Status.busy => _C.busy,
                                }),
                    ),
                  ]),
                ),
              ),
          ]),
          const SizedBox(height: 12),
          const Row(children: [
            _Legend(_C.blue, 'Siap main'),
            SizedBox(width: 14),
            _Legend(_C.soon, 'Segera selesai'),
            SizedBox(width: 14),
            _Legend(_C.busy, 'Terisi'),
          ]),
        ]),
      );
}

class _Legend extends StatelessWidget {
  final Color c;
  final String t;
  const _Legend(this.c, this.t);
  @override
  Widget build(BuildContext context) => Row(children: [
        Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: c, shape: BoxShape.circle)),
        const SizedBox(width: 5),
        Text(t, style: const TextStyle(fontSize: 11, color: _C.muted)),
      ]);
}

// ---------- Top bar ----------
class _TopBar extends StatelessWidget {
  const _TopBar();
  @override
  Widget build(BuildContext context) => Row(children: [
        const Expanded(
          child: Text('Booking meja',
              style: TextStyle(
                  fontSize: 22, fontWeight: FontWeight.w800, color: _C.navy)),
        ),
        IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications_none_rounded, color: _C.navy)),
        const CircleAvatar(
            radius: 18,
            backgroundColor: _C.blue,
            child: Icon(Icons.person, size: 20, color: Colors.white)),
      ]);
}

// ---------- Outlet ----------
class _OutletCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _C.navy,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Icon(Icons.storefront_outlined, size: 16, color: Colors.white70),
            const SizedBox(width: 6),
            const Text('Outlet aktif',
                style: TextStyle(fontSize: 12, color: Colors.white70)),
            const Spacer(),
            TextButton(
              onPressed: () {},
              style: TextButton.styleFrom(
                  foregroundColor: Colors.white,
                  backgroundColor: Colors.white12,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  minimumSize: const Size(0, 30)),
              child: const Text('Ganti cabang', style: TextStyle(fontSize: 12)),
            ),
          ]),
          const SizedBox(height: 10),
          const Text('Senayan Arena Lt. 3',
              style: TextStyle(
                  fontSize: 22, fontWeight: FontWeight.w800, color: Colors.white)),
          const SizedBox(height: 4),
          const Text('Fairground SCBD Lot 14, Gelora, Jakarta Pusat',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12, color: Colors.white70)),
          const SizedBox(height: 16),
          Row(children: [
            const Text('10 dari 14 meja kosong',
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.white)),
            const Spacer(),
            Text('71% siap main',
                style: TextStyle(fontSize: 12, color: Colors.blue.shade200)),
          ]),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: const LinearProgressIndicator(
                value: 0.71,
                minHeight: 6,
                backgroundColor: Colors.white24,
                color: Color(0xFF6C74FF)),
          ),
          const SizedBox(height: 8),
          const Text('10 tersedia  ·  2 hampir selesai  ·  2 terpakai',
              style: TextStyle(fontSize: 11, color: Colors.white60)),
        ]),
      );
}

// ---------- Kartu meja (dengan foto) ----------
class _MejaCard extends StatelessWidget {
  final _Meja meja;
  final bool selected;
  final VoidCallback onTap;
  const _MejaCard(
      {required this.meja, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final soon = meja.status == _Status.soon;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        decoration: BoxDecoration(
          color: _C.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color: selected ? _C.blue : _C.line, width: selected ? 2 : 1),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Foto
          Stack(children: [
            AspectRatio(
              aspectRatio: 16 / 9,
              child: _FotoCarousel(fotos: meja.fotos),
            ),
            Positioned.fill(
              child: IgnorePointer(child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Colors.black.withOpacity(.45)],
                    stops: const [.55, 1],
                  ),
                ),
              )),
            ),
            Positioned(
                left: 12, top: 12, child: _Pill(meja.kategori, _C.navy)),
            Positioned(
              right: 12,
              top: 12,
              child: _Pill(
                  soon ? 'Segera selesai' : 'Tersedia', soon ? _C.warn : _C.blue),
            ),
            Positioned(
              left: 12,
              bottom: 10,
              child: Text(meja.ukuran,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w700)),
            ),
          ]),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${meja.id} · ${meja.nama}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: _C.navy)),
              const SizedBox(height: 2),
              Text('${meja.lokasi}  ·  ${meja.catatan}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      fontSize: 12, color: soon ? _C.warn : _C.muted)),
              const SizedBox(height: 10),
              Wrap(spacing: 6, runSpacing: 6, children: [
                for (final f in meja.fasilitas)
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
                        text: _rp(meja.tarif),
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
                  onPressed: onTap,
                  style: FilledButton.styleFrom(
                    backgroundColor: selected ? _C.blue : _C.bg,
                    foregroundColor: selected ? Colors.white : _C.navy,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text(selected
                      ? 'Terpilih'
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
                color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
      );
}

// ---------- Bar bawah ----------
class _BottomBar extends StatelessWidget {
  final _Meja meja;
  final VoidCallback onNext;
  const _BottomBar({required this.meja, required this.onNext});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: _C.line)),
        ),
        child: Row(children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: fotoMeja(meja.fotos.first, width: 48, height: 48),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('${meja.id} · ${meja.nama}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: _C.navy)),
                  Text('2 jam · ${_rp(meja.tarif * 2)}',
                      style: const TextStyle(fontSize: 12, color: _C.muted)),
                ]),
          ),
          FilledButton(
            onPressed: onNext,
            style: FilledButton.styleFrom(
                backgroundColor: _C.blue,
                padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12))),
            child: const Text('Lanjut'),
          ),
        ]),
      );
}

// ---------- Carousel foto meja (geser kiri/kanan) ----------
class _FotoCarousel extends StatefulWidget {
  final List<String> fotos;
  const _FotoCarousel({required this.fotos});
  @override
  State<_FotoCarousel> createState() => _FotoCarouselState();
}

class _FotoCarouselState extends State<_FotoCarousel> {
  int _i = 0;
  @override
  Widget build(BuildContext context) => Stack(fit: StackFit.expand, children: [
        PageView.builder(
          itemCount: widget.fotos.length,
          onPageChanged: (v) => setState(() => _i = v),
          itemBuilder: (_, k) => fotoMeja(widget.fotos[k]),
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