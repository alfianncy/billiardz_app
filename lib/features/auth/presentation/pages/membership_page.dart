import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'booking_page.dart'; // untuk tombol "Pakai di Booking"

// ============================================================
//  WARNA
// ============================================================
class _C {
  static const blue = Color(0xFF1B1FD8);
  static const deep = Color(0xFF0B0BBF);
  static const navy = Color(0xFF0F1B4D);
  static const ink = Color(0xFF1A1B2E);
  static const bg = Color(0xFFF8F7FF);
  static const lavender = Color(0xFFE9E9F9);
  static const tonal = Color(0xFFEDEDFA);
  static const line = Color(0xFFECEDF6);
  static const muted = Color(0xFF666B88);
  static const peach = Color(0xFFFFDAD6);
  static const peachText = Color(0xFF7A1F16);
}

const _shadow = [
  BoxShadow(color: Color(0x0F1B1FD8), blurRadius: 16, offset: Offset(0, 5)),
];

// ============================================================
//  DATA (dummy — nanti ganti dengan data API membership)
// ============================================================
class _Kupon {
  final String judul, info;
  const _Kupon(this.judul, this.info);
}

class _Reward {
  final String judul, desc;
  final int poin;
  const _Reward(this.judul, this.desc, this.poin);
}

const _rewards = [
  _Reward('Voucher Diskon Rp 10.000', 'Potongan langsung untuk booking apa pun', 300),
  _Reward('Free 1 Minuman', 'Cold brew tea atau espresso saat check-in', 500),
  _Reward('Free 30 Menit Main', 'Tambahan waktu main di meja reguler', 800),
];

class _Manfaat {
  final IconData ikon;
  final String judul, desc, detail;
  const _Manfaat(this.ikon, this.judul, this.desc, this.detail);
}

const _manfaat = [
  _Manfaat(Icons.percent, 'Diskon Sewa Meja 15%',
      'Berlaku setiap hari tanpa batas minimal jam main',
      'Diskon 15% otomatis diterapkan pada tarif sewa meja di semua cabang. Tidak berlaku untuk paket event dan turnamen.'),
  _Manfaat(Icons.sports_baseball_outlined, 'Gratis Sewa Stick Carbon',
      'Pilihan custom carbon cue di setiap sesi kunjungan',
      'Pilih stick carbon custom di kasir tanpa biaya tambahan, maksimal 1 stick per sesi booking.'),
  _Manfaat(Icons.verified_outlined, 'Akses Prioritas Meja VIP',
      'Dapat reservasi room Brunswick & Snooker tanpa antre',
      'Member Gold dapat memesan room VIP dan meja snooker lebih dulu, 24 jam sebelum dibuka untuk umum.'),
  _Manfaat(Icons.local_cafe_outlined, 'Free Welcome Drink',
      'Pilihan cold brew tea atau espresso saat check-in',
      'Tunjukkan kartu member saat check-in untuk menukarkan 1 minuman selamat datang per kunjungan.'),
];

const _syarat = [
  'Keanggotaan berlaku 12 bulan sejak tanggal aktivasi dan dapat diperpanjang.',
  'Poin reward diperoleh dari setiap transaksi booking yang berstatus lunas.',
  'Poin dan kupon tidak dapat diuangkan atau dipindahtangankan.',
  'Diskon member tidak dapat digabung dengan promo lain kecuali dinyatakan berbeda.',
  'Kenaikan tier dihitung dari total poin yang terkumpul selama masa keanggotaan.',
  'Billiardz berhak mengubah manfaat dan ketentuan dengan pemberitahuan sebelumnya.',
];

String _num(int v) =>
    v.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]}.');

// ============================================================
//  HALAMAN MEMBERSHIP
// ============================================================
class MembershipPage extends StatefulWidget {
  const MembershipPage({super.key});
  @override
  State<MembershipPage> createState() => _MembershipPageState();
}

class _MembershipPageState extends State<MembershipPage> {
  static const _nama = 'Alex Pratama';
  static const _idMember = 'BLZ-8829-GOLD';
  static const _targetPoin = 2000;
  static const _totalPoinTier = 1450; // poin untuk progress tier (tidak berkurang saat ditukar)

  int _poin = 1450; // poin yang bisa ditukar
  final List<_Kupon> _kupon = [
    const _Kupon('Diskon Sewa Meja 15%', 'Berlaku sampai akhir bulan'),
    const _Kupon('Gratis Sewa Stick Carbon', 'Berlaku 1 kali pakai'),
    const _Kupon('Free Welcome Drink', 'Tunjukkan saat check-in'),
  ];

  int get _sisa => (_targetPoin - _totalPoinTier).clamp(0, _targetPoin);

  void _snack(String t) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
          content: Text(t),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2)));
  }

  // ---------- aksi ----------
  void _salinId() {
    Clipboard.setData(const ClipboardData(text: _idMember));
    _snack('ID member disalin: $_idMember');
  }

  Widget _sheetJudul(String t, {String? sub}) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(t,
                style: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.w800, color: _C.ink)),
            if (sub != null)
              Text(sub, style: const TextStyle(fontSize: 12, color: _C.muted)),
          ]),
        ),
      );

  void _tukarPoin() {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => SafeArea(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            _sheetJudul('Tukar Poin', sub: 'Poin kamu: ${_num(_poin)} Pts'),
            for (final r in _rewards)
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                leading: const CircleAvatar(
                    backgroundColor: _C.lavender,
                    child: Icon(Icons.card_giftcard, color: _C.blue, size: 20)),
                title: Text(r.judul,
                    style: const TextStyle(
                        fontWeight: FontWeight.w800, fontSize: 14)),
                subtitle: Text(r.desc, style: const TextStyle(fontSize: 12)),
                trailing: FilledButton(
                  onPressed: _poin >= r.poin
                      ? () {
                          setState(() {
                            _poin -= r.poin;
                            _kupon.add(_Kupon(r.judul, 'Berlaku 30 hari'));
                          });
                          setS(() {});
                          _snack('${r.judul} masuk ke kuponmu');
                        }
                      : null,
                  style: FilledButton.styleFrom(
                      backgroundColor: _C.blue,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      minimumSize: const Size(0, 36),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10))),
                  child: Text('${_num(r.poin)} Pts',
                      style: const TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w800)),
                ),
              ),
            const SizedBox(height: 10),
          ]),
        ),
      ),
    );
  }

  void _lihatKupon() {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      builder: (ctx) => SafeArea(
        child: ConstrainedBox(
          constraints:
              BoxConstraints(maxHeight: MediaQuery.of(context).size.height * .7),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            _sheetJudul('Kupon aktif', sub: '${_kupon.length} kupon tersedia'),
            Flexible(
              child: _kupon.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.all(32),
                      child: Text('Belum ada kupon aktif',
                          style: TextStyle(color: _C.muted)))
                  : ListView(shrinkWrap: true, children: [
                      for (final k in _kupon)
                        ListTile(
                          contentPadding:
                              const EdgeInsets.symmetric(horizontal: 20),
                          leading: const CircleAvatar(
                              backgroundColor: _C.lavender,
                              child: Icon(Icons.confirmation_number_outlined,
                                  color: _C.blue, size: 20)),
                          title: Text(k.judul,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w800, fontSize: 14)),
                          subtitle: Text(k.info,
                              style: const TextStyle(fontSize: 12)),
                          trailing: OutlinedButton(
                            onPressed: () {
                              Navigator.pop(ctx);
                              Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) => const BookingPage()));
                            },
                            style: OutlinedButton.styleFrom(
                                foregroundColor: _C.blue,
                                side: const BorderSide(color: _C.line),
                                minimumSize: const Size(0, 34),
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 12),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10))),
                            child: const Text('Pakai',
                                style: TextStyle(
                                    fontSize: 12, fontWeight: FontWeight.w800)),
                          ),
                        ),
                    ]),
            ),
            const SizedBox(height: 10),
          ]),
        ),
      ),
    );
  }

  void _detailManfaat(_Manfaat m) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        icon: CircleAvatar(
            radius: 24,
            backgroundColor: _C.lavender,
            child: Icon(m.ikon, color: _C.blue)),
        title: Text(m.judul, textAlign: TextAlign.center),
        content: Text(m.detail),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Mengerti')),
        ],
      ),
    );
  }

  void _upgrade() {
    final cukup = _totalPoinTier >= _targetPoin;
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Align(
                alignment: Alignment.centerLeft,
                child: Text('Upgrade ke Platinum',
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: _C.ink))),
            const SizedBox(height: 12),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(child: _kolomTier('GOLD', 'Saat ini', const [
                'Diskon sewa meja 15%',
                'Gratis stick carbon',
                'Prioritas meja VIP',
                'Free welcome drink',
              ], false)),
              const SizedBox(width: 10),
              Expanded(child: _kolomTier('PLATINUM', 'Target', const [
                'Diskon sewa meja 25%',
                'Semua manfaat Gold',
                'Free 1 jam main / bulan',
                'Prioritas event turnamen',
              ], true)),
            ]),
            const SizedBox(height: 14),
            Text(
                cukup
                    ? 'Poinmu sudah cukup untuk naik tier.'
                    : 'Kumpulkan ${_num(_sisa)} poin lagi untuk naik ke Platinum.',
                style: const TextStyle(fontSize: 12.5, color: _C.muted)),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton(
                style: FilledButton.styleFrom(
                    backgroundColor: _C.deep,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12))),
                onPressed: () {
                  Navigator.pop(ctx);
                  if (cukup) {
                    _snack('Permintaan upgrade ke Platinum dikirim');
                  } else {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const BookingPage()));
                  }
                },
                child: Text(cukup ? 'Upgrade sekarang' : 'Kumpulkan poin — Booking',
                    style: const TextStyle(fontWeight: FontWeight.w800)),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _kolomTier(String nama, String tag, List<String> isi, bool sorot) =>
      Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: sorot ? _C.lavender : _C.bg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: sorot ? _C.blue.withOpacity(.4) : _C.line),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(nama,
              style: TextStyle(
                  fontSize: 12,
                  letterSpacing: 1,
                  fontWeight: FontWeight.w800,
                  color: sorot ? _C.blue : _C.ink)),
          Text(tag, style: const TextStyle(fontSize: 10.5, color: _C.muted)),
          const SizedBox(height: 8),
          for (final t in isi)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Icon(Icons.check, size: 14, color: sorot ? _C.blue : _C.muted),
                const SizedBox(width: 5),
                Expanded(
                    child: Text(t,
                        style: const TextStyle(fontSize: 11.5, height: 1.25))),
              ]),
            ),
        ]),
      );

  void _syaratKetentuan() {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      builder: (ctx) => SafeArea(
        child: ConstrainedBox(
          constraints:
              BoxConstraints(maxHeight: MediaQuery.of(context).size.height * .75),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            _sheetJudul('Syarat & Ketentuan Membership'),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                children: [
                  for (var i = 0; i < _syarat.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 22,
                              height: 22,
                              alignment: Alignment.center,
                              decoration: const BoxDecoration(
                                  color: _C.lavender, shape: BoxShape.circle),
                              child: Text('${i + 1}',
                                  style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      color: _C.blue)),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                                child: Text(_syarat[i],
                                    style: const TextStyle(
                                        fontSize: 13, height: 1.4))),
                          ]),
                    ),
                ],
              ),
            ),
          ]),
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
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          _topBar(),
          const SizedBox(height: 18),
          const Text('Membership Billiardz',
              style: TextStyle(
                  fontSize: 22, fontWeight: FontWeight.w800, color: _C.ink)),
          const SizedBox(height: 2),
          const Text('Status & Keuntungan Member Aktif',
              style: TextStyle(fontSize: 13, color: _C.muted)),
          const SizedBox(height: 16),
          _kartuMember(),
          const SizedBox(height: 16),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
                child: _statCard('Poin Reward', Icons.toll_outlined,
                    _num(_poin), 'Pts', 'Tukar Poin', _tukarPoin)),
            const SizedBox(width: 14),
            Expanded(
                child: _statCard('Voucher Aktif',
                    Icons.confirmation_number_outlined, '${_kupon.length}',
                    'Kupon', 'Lihat Kupon', _lihatKupon)),
          ]),
          const SizedBox(height: 16),
          _progress(),
          const SizedBox(height: 22),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  const Expanded(
                    child: Text('Keuntungan Gold Member',
                        style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: _C.ink)),
                  ),
                  Text('${_manfaat.length} Manfaat Aktif',
                      style: const TextStyle(
                          fontSize: 11,
                          letterSpacing: .3,
                          fontWeight: FontWeight.w800,
                          color: _C.blue)),
                ]),
          ),
          const SizedBox(height: 12),
          _daftarManfaat(),
          const SizedBox(height: 22),
          SizedBox(
            height: 56,
            child: FilledButton(
              onPressed: _upgrade,
              style: FilledButton.styleFrom(
                  backgroundColor: _C.deep,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12))),
              child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text('Upgrade ke Platinum',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                SizedBox(width: 10),
                Icon(Icons.arrow_forward, size: 18),
              ]),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 50,
            child: FilledButton(
              onPressed: _syaratKetentuan,
              style: FilledButton.styleFrom(
                  backgroundColor: _C.tonal,
                  foregroundColor: _C.ink,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12))),
              child: const Text('Syarat & Ketentuan Membership',
                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700)),
            ),
          ),
        ],
      ),
    );
  }

  // ---------- Top bar ----------
  Widget _topBar() => Row(children: [
        if (Navigator.of(context).canPop())
          IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back, color: _C.ink)),
        Container(
          width: 42,
          height: 42,
          decoration:
              const BoxDecoration(color: _C.blue, shape: BoxShape.circle),
          child: const Icon(Icons.directions_run, color: Colors.white, size: 22),
        ),
        const SizedBox(width: 10),
        const Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('BILLIARDZ',
                style: TextStyle(
                    fontSize: 19,
                    letterSpacing: .3,
                    fontWeight: FontWeight.w800,
                    color: _C.ink)),
            Text('MEMBER',
                style: TextStyle(
                    fontSize: 10,
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.w800,
                    color: _C.blue)),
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

  // ---------- Kartu member ----------
  Widget _kartuMember() {
    final thn = DateTime.now().year;
    return GestureDetector(
      onTap: _salinId,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0000C8), Color(0xFF1417C4), Color(0xFF3A3F6E)],
            stops: [0, .62, 1],
          ),
          boxShadow: const [
            BoxShadow(
                color: Color(0x401B1FD8),
                blurRadius: 24,
                offset: Offset(0, 12)),
          ],
        ),
        child: Stack(children: [
          Positioned(
            right: -6,
            top: 18,
            child: Icon(Icons.directions_run,
                size: 130, color: Colors.white.withOpacity(.08)),
          ),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                    color: Colors.white.withOpacity(.16),
                    borderRadius: BorderRadius.circular(10)),
                child: const Icon(Icons.sports_bar_outlined,
                    color: Colors.white, size: 20),
              ),
              const SizedBox(width: 10),
              const Text('BILLIARDZ',
                  style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: Colors.white)),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                decoration: BoxDecoration(
                    color: _C.peach, borderRadius: BorderRadius.circular(20)),
                child: const Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.star, size: 13, color: _C.peachText),
                  SizedBox(width: 5),
                  Text('GOLD MEMBER',
                      style: TextStyle(
                          fontSize: 10.5,
                          letterSpacing: .8,
                          fontWeight: FontWeight.w800,
                          color: _C.peachText)),
                ]),
              ),
            ]),
            const SizedBox(height: 26),
            const Text('NAMA ANGGOTA',
                style: TextStyle(
                    fontSize: 10,
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.w700,
                    color: Colors.white70)),
            const SizedBox(height: 4),
            const Text(_nama,
                style: TextStyle(
                    fontSize: 30,
                    height: 1.1,
                    fontWeight: FontWeight.w800,
                    color: Colors.white)),
            const SizedBox(height: 8),
            const Text('ID: $_idMember',
                style: TextStyle(
                    fontSize: 12.5,
                    letterSpacing: 1.1,
                    fontFamily: 'monospace',
                    color: Colors.white70)),
            const SizedBox(height: 22),
            Container(height: 1, color: Colors.white24),
            const SizedBox(height: 12),
            const Text('Masa Berlaku',
                style: TextStyle(fontSize: 11, color: Colors.white70)),
            const SizedBox(height: 3),
            Text('Berlaku s/d: 31 Des $thn',
                style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: Colors.white)),
          ]),
        ]),
      ),
    );
  }

  // ---------- Kartu statistik ----------
  Widget _statCard(String label, IconData ikon, String nilai, String satuan,
      String tombol, VoidCallback tap) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: _shadow),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
            child: Text(label,
                style: const TextStyle(fontSize: 12, color: _C.muted)),
          ),
          Container(
            width: 32,
            height: 32,
            decoration: const BoxDecoration(
                color: _C.lavender, shape: BoxShape.circle),
            child: Icon(ikon, size: 16, color: _C.blue),
          ),
        ]),
        const SizedBox(height: 16),
        Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
          Text(nilai,
              style: const TextStyle(
                  fontSize: 27, fontWeight: FontWeight.w800, color: _C.ink)),
          const SizedBox(width: 5),
          Text(satuan,
              style: const TextStyle(
                  fontSize: 12, fontWeight: FontWeight.w600, color: _C.muted)),
        ]),
        const SizedBox(height: 14),
        SizedBox(
          width: double.infinity,
          height: 42,
          child: FilledButton(
            onPressed: tap,
            style: FilledButton.styleFrom(
                backgroundColor: _C.tonal,
                foregroundColor: _C.blue,
                elevation: 0,
                padding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10))),
            child: Text(tombol,
                style:
                    const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
          ),
        ),
      ]),
    );
  }

  // ---------- Progress level ----------
  Widget _progress() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: _shadow),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Text('Progress Level',
              style: TextStyle(
                  fontSize: 13.5, fontWeight: FontWeight.w800, color: _C.ink)),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
            decoration: BoxDecoration(
                color: _C.lavender, borderRadius: BorderRadius.circular(10)),
            child: const Text('Tier Gold',
                style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: _C.blue)),
          ),
          const Spacer(),
          Text('${_num(_totalPoinTier)} / ${_num(_targetPoin)} Pts',
              style: const TextStyle(
                  fontSize: 11.5,
                  letterSpacing: .3,
                  fontWeight: FontWeight.w800,
                  color: _C.ink)),
        ]),
        const SizedBox(height: 14),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: (_totalPoinTier / _targetPoin).clamp(0.0, 1.0),
            minHeight: 9,
            backgroundColor: _C.lavender,
            color: _C.deep,
          ),
        ),
        const SizedBox(height: 14),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Padding(
            padding: EdgeInsets.only(top: 1),
            child: Icon(Icons.info_outline, size: 17, color: _C.blue),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text.rich(TextSpan(
                style: const TextStyle(
                    fontSize: 12.5, height: 1.45, color: _C.muted),
                children: [
                  const TextSpan(text: 'Kumpulkan '),
                  TextSpan(
                      text: '${_num(_sisa)} poin lagi',
                      style: const TextStyle(
                          fontWeight: FontWeight.w800, color: _C.ink)),
                  const TextSpan(text: ' untuk naik ke tier '),
                  const TextSpan(
                      text: 'Platinum',
                      style: TextStyle(
                          fontWeight: FontWeight.w800, color: _C.blue)),
                  const TextSpan(
                      text: ' dan nikmati diskon sewa meja 25%.'),
                ])),
          ),
        ]),
      ]),
    );
  }

  // ---------- Daftar manfaat ----------
  Widget _daftarManfaat() {
    return Container(
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: _shadow),
      clipBehavior: Clip.antiAlias,
      child: Column(children: [
        for (var i = 0; i < _manfaat.length; i++) ...[
          InkWell(
            onTap: () => _detailManfaat(_manfaat[i]),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: const BoxDecoration(
                      color: _C.lavender, shape: BoxShape.circle),
                  child: Icon(_manfaat[i].ikon, size: 20, color: _C.blue),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_manfaat[i].judul,
                            style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: _C.ink)),
                        const SizedBox(height: 3),
                        Text(_manfaat[i].desc,
                            style: const TextStyle(
                                fontSize: 12.5, height: 1.4, color: _C.muted)),
                      ]),
                ),
              ]),
            ),
          ),
          if (i != _manfaat.length - 1)
            const Divider(height: 1, color: _C.line),
        ],
      ]),
    );
  }
}