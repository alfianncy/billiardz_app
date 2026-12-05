import 'package:flutter/material.dart';
import 'package:billiardz/features/billiard_booking/application/services/membership_service.dart';
import '../../application/services/auth_session.dart';

class _Tier {
  final String name;
  final int minPoin;
  final int? nextPoin;
  final String? nextName;
  final int diskon;
  final List<_Benefit> benefits;

  const _Tier({
    required this.name,
    required this.minPoin,
    required this.nextPoin,
    required this.nextName,
    required this.diskon,
    required this.benefits,
  });
}

class _Benefit {
  final IconData icon;
  final String title;
  final String desc;
  const _Benefit(this.icon, this.title, this.desc);
}

const _silver = _Tier(
  name: 'Silver',
  minPoin: 0,
  nextPoin: 1000,
  nextName: 'Gold',
  diskon: 5,
  benefits: [
    _Benefit(Icons.percent_rounded, 'Diskon Sewa Meja 5%',
        'Berlaku setiap hari tanpa batas minimal jam main'),
    _Benefit(Icons.stars_rounded, 'Kumpulkan Poin Reward',
        'Setiap transaksi booking menambah poin member'),
    _Benefit(Icons.local_cafe_outlined, 'Promo Member',
        'Akses promo khusus member di hari tertentu'),
  ],
);

const _gold = _Tier(
  name: 'Gold',
  minPoin: 1000,
  nextPoin: 2000,
  nextName: 'Platinum',
  diskon: 15,
  benefits: [
    _Benefit(Icons.percent_rounded, 'Diskon Sewa Meja 15%',
        'Berlaku setiap hari tanpa batas minimal jam main'),
    _Benefit(Icons.sports_baseball_outlined, 'Gratis Sewa Stick Carbon',
        'Pilihan custom carbon cue di setiap sesi kunjungan'),
    _Benefit(Icons.verified_outlined, 'Akses Prioritas Meja VIP',
        'Dapat reservasi room Brunswick & Snooker tanpa antre'),
    _Benefit(Icons.local_cafe_outlined, 'Free Welcome Drink',
        'Pilihan cold brew tea atau espresso saat check-in'),
  ],
);

const _platinum = _Tier(
  name: 'Platinum',
  minPoin: 2000,
  nextPoin: null,
  nextName: null,
  diskon: 25,
  benefits: [
    _Benefit(Icons.percent_rounded, 'Diskon Sewa Meja 25%',
        'Berlaku setiap hari tanpa batas minimal jam main'),
    _Benefit(Icons.sports_baseball_outlined, 'Gratis Sewa Stick Carbon',
        'Pilihan custom carbon cue di setiap sesi kunjungan'),
    _Benefit(Icons.verified_outlined, 'Akses Prioritas Meja VIP',
        'Dapat reservasi room Brunswick & Snooker tanpa antre'),
    _Benefit(Icons.local_cafe_outlined, 'Free Welcome Drink',
        'Pilihan cold brew tea atau espresso saat check-in'),
    _Benefit(Icons.event_available_outlined, 'Reservasi Prioritas Akhir Pekan',
        'Slot weekend dibuka lebih awal khusus Platinum'),
  ],
);

_Tier _tierOf(String level) {
  final l = level.toLowerCase();
  if (l.contains('plat')) return _platinum;
  if (l.contains('gold')) return _gold;
  return _silver;
}

class MembershipPage extends StatefulWidget {
  /// ID user yang login. Sementara 1 sampai fitur login selesai.
  final int userId;

  const MembershipPage({super.key, this.userId = 1});

  @override
  State<MembershipPage> createState() => _MembershipPageState();
}

class _MembershipPageState extends State<MembershipPage> {
  static const Color _primary = Color(0xFF0000C8);
  static const Color _bg = Color(0xFFFBF8FF);
  static const Color _tonal = Color(0xFFEFEDFB);
  static const Color _textDark = Color(0xFF14142B);
  static const Color _textMuted = Color(0xFF55556A);
  static const int _hargaVoucher = 500;

  final _service = MembershipService();
  MembershipData? _data;
  bool _loading = true;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final d = await _service.getMembership(widget.userId);
      if (!mounted) return;
      setState(() {
        _data = d;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  // ===== Helper =====
  static String _angka(int v) {
    final s = v.toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
      buf.write(s[i]);
    }
    return buf.toString();
  }

  static const _bulan = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
  ];

  static String _tanggal(String s) {
    if (s.length < 10) return s.isEmpty ? '-' : s;
    final d = DateTime.tryParse(s.substring(0, 10));
    if (d == null) return s;
    return '${d.day} ${_bulan[d.month - 1]} ${d.year}';
  }

  void _toast(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg)));
  }

  // ===== Aksi =====
  Future<void> _aktifkan() async {
    setState(() => _busy = true);
    try {
      final d = await _service.createMembership(widget.userId);
      if (!mounted) return;
      setState(() => _data = d);
      _toast('Membership berhasil diaktifkan');
    } catch (e) {
      _toast('$e');
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _tukarPoin(MembershipData d) async {
    if (d.poin < _hargaVoucher) {
      _toast('Poin belum cukup. Minimal $_hargaVoucher poin untuk 1 kupon.');
      return;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Tukar Poin'),
        content: Text(
            'Tukar $_hargaVoucher poin dengan 1 kupon diskon? Sisa poin kamu menjadi ${_angka(d.poin - _hargaVoucher)}.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Tukar')),
        ],
      ),
    );
    if (ok != true) return;

    setState(() => _busy = true);
    try {
      final baru =
          await _service.updateMembership(d, poin: d.poin - _hargaVoucher);
      if (!mounted) return;
      setState(() => _data = baru);
      _toast('Berhasil menukar $_hargaVoucher poin');
    } catch (e) {
      _toast('$e');
    }
    if (mounted) setState(() => _busy = false);
  }

  void _lihatKupon(MembershipData d) {
    final jumlah = d.poin ~/ _hargaVoucher;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Kupon Tersedia'),
        content: Text(jumlah > 0
            ? 'Kamu bisa menukar $jumlah kupon diskon dengan poin saat ini. 1 kupon = $_hargaVoucher poin.'
            : 'Belum ada kupon yang bisa ditukar. Kumpulkan minimal $_hargaVoucher poin.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Tutup')),
        ],
      ),
    );
  }

  Future<void> _upgrade(MembershipData d, _Tier tier) async {
    if (tier.nextPoin == null || tier.nextName == null) return;
    if (d.poin < tier.nextPoin!) {
      _toast(
          'Butuh ${_angka(tier.nextPoin! - d.poin)} poin lagi untuk naik ke ${tier.nextName}.');
      return;
    }
    final target = tier.nextName == 'Platinum' ? _platinum : _gold;
    setState(() => _busy = true);
    try {
      final baru = await _service.updateMembership(
        d,
        level: target.name,
        diskonPersen: target.diskon,
      );
      if (!mounted) return;
      setState(() => _data = baru);
      _toast('Selamat! Level kamu sekarang ${target.name}');
    } catch (e) {
      _toast('$e');
    }
    if (mounted) setState(() => _busy = false);
  }

  void _syarat() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Syarat & Ketentuan'),
        content: const SingleChildScrollView(
          child: Text(
            '1. Membership berlaku sesuai masa berlaku yang tertera.\n'
            '2. Poin diperoleh dari setiap transaksi booking yang lunas.\n'
            '3. Level naik otomatis saat poin mencapai batas level berikutnya.\n'
            '4. Poin yang sudah ditukar tidak dapat dikembalikan.\n'
            '5. Diskon level tidak dapat digabung dengan promo lain.',
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Mengerti')),
        ],
      ),
    );
  }

  // ===== UI =====
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator(color: _primary))
            : _error != null
                ? _buildError()
                : _data == null
                    ? _buildEmpty()
                    : RefreshIndicator(
                        color: _primary,
                        onRefresh: _load,
                        child: _buildContent(_data!),
                      ),
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_rounded, size: 56, color: _textMuted),
            const SizedBox(height: 12),
            const Text('Gagal memuat membership',
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: _textDark)),
            const SizedBox(height: 6),
            Text(_error ?? '',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12, color: _textMuted)),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _load,
              style: ElevatedButton.styleFrom(
                  backgroundColor: _primary, foregroundColor: Colors.white),
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Coba lagi'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.workspace_premium_outlined,
                size: 64, color: _primary),
            const SizedBox(height: 12),
            const Text('Kamu belum menjadi member',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: _textDark)),
            const SizedBox(height: 6),
            const Text(
              'Aktifkan membership untuk mendapatkan diskon sewa meja dan poin reward.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: _textMuted),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _busy ? null : _aktifkan,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                child: _busy
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white))
                    : const Text('Aktifkan Membership',
                        style: TextStyle(fontWeight: FontWeight.w800)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(MembershipData d) {
    final tier = _tierOf(d.level);
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        const Text('Membership Billiardz',
            style: TextStyle(
                fontSize: 24, fontWeight: FontWeight.w800, color: _textDark)),
        const SizedBox(height: 2),
        const Text('Status & Keuntungan Member Aktif',
            style: TextStyle(fontSize: 13, color: _textMuted)),
        const SizedBox(height: 16),
        _buildMemberCard(d, tier),
        const SizedBox(height: 16),
        _buildStats(d),
        const SizedBox(height: 16),
        _buildProgress(d, tier),
        const SizedBox(height: 20),
        _buildBenefits(tier),
        const SizedBox(height: 16),
        _buildUpgradeButton(d, tier),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: _syarat,
            style: ElevatedButton.styleFrom(
              backgroundColor: _tonal,
              foregroundColor: _textDark,
              elevation: 0,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Syarat & Ketentuan Membership',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
          ),
        ),
      ],
    );
  }

  Widget _buildMemberCard(MembershipData d, _Tier tier) {
    final idMember =
        'BLZ-${d.userId.toString().padLeft(4, '0')}-${tier.name.toUpperCase()}';
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0000C8), Color(0xFF1A1AD0), Color(0xFF3A3F6B)],
        ),
        boxShadow: [
          BoxShadow(
            color: _primary.withOpacity(0.25),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.18),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.local_bar_rounded,
                    color: Colors.white, size: 20),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text('BILLIARDZ',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.5)),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFDAD3),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.star_rounded,
                        size: 13, color: Color(0xFF5C1A10)),
                    const SizedBox(width: 4),
                    Text('${tier.name.toUpperCase()} MEMBER',
                        style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5,
                            color: Color(0xFF5C1A10))),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          Text('NAMA ANGGOTA',
              style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                  color: Colors.white.withOpacity(0.7))),
          const SizedBox(height: 4),
          Text(d.namaLengkap,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text('ID: $idMember',
              style: TextStyle(
                  fontSize: 12,
                  letterSpacing: 0.8,
                  fontFamily: 'monospace',
                  color: Colors.white.withOpacity(0.8))),
          const SizedBox(height: 24),
          Divider(color: Colors.white.withOpacity(0.2), height: 1),
          const SizedBox(height: 12),
          Text('Masa Berlaku',
              style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Colors.white.withOpacity(0.7))),
          const SizedBox(height: 2),
          Text('Berlaku s/d: ${_tanggal(d.tanggalBerakhir)}',
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }

  Widget _buildStats(MembershipData d) {
    final kupon = d.poin ~/ _hargaVoucher;
    return Row(
      children: [
        Expanded(
          child: _statCard(
            label: 'Poin Reward',
            icon: Icons.toll_outlined,
            value: _angka(d.poin),
            unit: 'Pts',
            button: 'Tukar Poin',
            onTap: _busy ? null : () => _tukarPoin(d),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _statCard(
            label: 'Voucher Aktif',
            icon: Icons.confirmation_number_outlined,
            value: '$kupon',
            unit: 'Kupon',
            button: 'Lihat Kupon',
            onTap: () => _lihatKupon(d),
          ),
        ),
      ],
    );
  }

  Widget _statCard({
    required String label,
    required IconData icon,
    required String value,
    required String unit,
    required String button,
    required VoidCallback? onTap,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(label,
                    style: const TextStyle(fontSize: 12, color: _textMuted)),
              ),
              Container(
                width: 32,
                height: 32,
                decoration: const BoxDecoration(
                    color: _tonal, shape: BoxShape.circle),
                child: Icon(icon, size: 17, color: _primary),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(value,
                  style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      color: _textDark)),
              const SizedBox(width: 4),
              Text(unit,
                  style: const TextStyle(fontSize: 12, color: _textMuted)),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 38,
            child: ElevatedButton(
              onPressed: onTap,
              style: ElevatedButton.styleFrom(
                backgroundColor: _tonal,
                foregroundColor: _primary,
                elevation: 0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
              child: Text(button,
                  style: const TextStyle(
                      fontWeight: FontWeight.w800, fontSize: 12)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgress(MembershipData d, _Tier tier) {
    final target = tier.nextPoin;
    final progress =
        target == null ? 1.0 : (d.poin / target).clamp(0.0, 1.0);
    final sisa = target == null ? 0 : (target - d.poin).clamp(0, 1 << 30);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('Progress Level',
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: _textDark)),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                    color: _tonal, borderRadius: BorderRadius.circular(8)),
                child: Text('Tier ${tier.name}',
                    style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: _primary)),
              ),
              const Spacer(),
              Text(
                target == null
                    ? '${_angka(d.poin)} Pts'
                    : '${_angka(d.poin)} / ${_angka(target)} Pts',
                style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: _textDark),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              backgroundColor: const Color(0xFFE2E0F2),
              valueColor: const AlwaysStoppedAnimation(_primary),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.info_outline_rounded,
                  size: 18, color: _primary),
              const SizedBox(width: 8),
              Expanded(
                child: target == null
                    ? const Text(
                        'Kamu sudah berada di level tertinggi. Nikmati semua keuntungan Platinum.',
                        style: TextStyle(
                            fontSize: 13, color: _textMuted, height: 1.4))
                    : Text.rich(
                        TextSpan(
                          style: const TextStyle(
                              fontSize: 13, color: _textMuted, height: 1.4),
                          children: [
                            const TextSpan(text: 'Kumpulkan '),
                            TextSpan(
                                text: '${_angka(sisa)} poin lagi',
                                style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    color: _textDark)),
                            const TextSpan(text: ' untuk naik ke tier '),
                            TextSpan(
                                text: tier.nextName,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    color: _primary)),
                            TextSpan(
                                text:
                                    ' dan nikmati diskon sewa meja ${tier.nextName == 'Platinum' ? 25 : 15}%.'),
                          ],
                        ),
                      ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBenefits(_Tier tier) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            children: [
              Expanded(
                child: Text('Keuntungan ${tier.name} Member',
                    style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: _textDark)),
              ),
              Text('${tier.benefits.length} Manfaat Aktif',
                  style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: _primary)),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: _cardDecoration(),
          child: Column(
            children: [
              for (int i = 0; i < tier.benefits.length; i++) ...[
                if (i > 0)
                  const Divider(height: 1, color: Color(0xFFEDEBF7)),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: const BoxDecoration(
                            color: _tonal, shape: BoxShape.circle),
                        child: Icon(tier.benefits[i].icon,
                            color: _primary, size: 22),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(tier.benefits[i].title,
                                style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: _textDark)),
                            const SizedBox(height: 3),
                            Text(tier.benefits[i].desc,
                                style: const TextStyle(
                                    fontSize: 12.5,
                                    color: _textMuted,
                                    height: 1.4)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildUpgradeButton(MembershipData d, _Tier tier) {
    final maxLevel = tier.nextName == null;
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: (_busy || maxLevel) ? null : () => _upgrade(d, tier),
        style: ElevatedButton.styleFrom(
          backgroundColor: _primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: const Color(0xFFB8B8E0),
          disabledForegroundColor: Colors.white,
          elevation: 0,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
        child: _busy
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: Colors.white))
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    maxLevel
                        ? 'Level Tertinggi Tercapai'
                        : 'Upgrade ke ${tier.nextName}',
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w800),
                  ),
                  if (!maxLevel) ...[
                    const SizedBox(width: 8),
                    const Icon(Icons.arrow_forward_rounded, size: 20),
                  ],
                ],
              ),
      ),
    );
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      boxShadow: [
        BoxShadow(
          color: _primary.withOpacity(0.06),
          blurRadius: 16,
          offset: const Offset(0, 5),
        ),
      ],
    );
  }
}