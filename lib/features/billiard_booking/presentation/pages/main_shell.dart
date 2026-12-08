import 'package:flutter/material.dart';
import '../providers/booking_notifier.dart';
import 'billiardz_logo.dart';
import 'home_page.dart';
import 'booking_page.dart';
import 'membership_page.dart';
import 'history_page.dart';
import 'profile_page.dart';
import 'notification_page.dart';

class MainShell extends StatefulWidget {
  /// 0 = Home, 1 = Booking, 2 = Member, 3 = Riwayat, 4 = Profil
  final int initialIndex;
  const MainShell({super.key, this.initialIndex = 0});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  static const Color _primary = Color(0xFF0A14E6);

  // Warna ikon dan tulisan menu bawah yang tidak aktif.
  static const Color _menuTidakAktif = Color(0xFF14142B);

  late int _index;
  final BookingNotifier _notifier = BookingNotifier();

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex;
  }

  @override
  void dispose() {
    _notifier.dispose();
    super.dispose();
  }

  void _pindah(int i) => setState(() => _index = i);

  /// Buka halaman notifikasi (dipanggil dari lonceng di header).
  void _bukaNotifikasi() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const NotificationPage()),
    );
  }

  Widget _halaman() {
    switch (_index) {
      case 1:
        return const BookingPage();
      case 2:
        return const MembershipPage();
      case 3:
        return HistoryPage(notifier: _notifier);
      case 4:
        return ProfilePage(notifier: _notifier);
      default:
        return HomePage(
          onBookNow: () => _pindah(1),
          onOpenMembership: () => _pindah(2),
        );
    }
  }

  PreferredSizeWidget? _header() {
    // Riwayat dan Profil memakai header bawaan halamannya sendiri.
    if (_index >= 3) return null;
    return AppBar(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.white,
      elevation: 0,
      titleSpacing: 16,
      title: const BilliardzLogo(
        ukuran: 34,
        tampilNama: true,
        horizontal: true,
        warnaNama: _primary,
      ),
      actions: [
        IconButton(
          onPressed: _bukaNotifikasi,
          icon: const Icon(Icons.notifications_none_rounded,
              color: Color(0xFF14142B)),
        ),
        Padding(
          padding: const EdgeInsets.only(right: 12),
          child: GestureDetector(
            onTap: () => _pindah(4),
            child: const CircleAvatar(
              radius: 16,
              backgroundColor: _primary,
              child: Icon(Icons.person, size: 18, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }

  // ------------------------------------------------------------
  // MENU BAWAH (NAVBAR)
  // Dibuat manual supaya warna ikon dan tulisan selalu terlihat,
  // tidak ikut berubah oleh tema aplikasi.
  // ------------------------------------------------------------

  /// Satu menu: ikon di atas, tulisan di bawah.
  /// Menu yang sedang dipilih berwarna biru dan tulisannya lebih tebal.
  Widget _itemMenu({
    required int nomor,
    required IconData ikon,
    required IconData ikonAktif,
    required String label,
  }) {
    final aktif = _index == nomor;
    final warna = aktif ? _primary : _menuTidakAktif;

    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _pindah(nomor),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(aktif ? ikonAktif : ikon, size: 26, color: warna),
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 1,
                style: TextStyle(
                  color: warna,
                  fontSize: 11.5,
                  fontWeight: aktif ? FontWeight.w800 : FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navbar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(top: BorderSide(color: Color(0xFFE3E7F2))),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
          child: Row(
            children: [
              _itemMenu(
                nomor: 0,
                ikon: Icons.home_outlined,
                ikonAktif: Icons.home,
                label: 'Home',
              ),
              _itemMenu(
                nomor: 1,
                ikon: Icons.table_restaurant_outlined,
                ikonAktif: Icons.table_restaurant,
                label: 'Booking',
              ),
              _itemMenu(
                nomor: 2,
                ikon: Icons.stars_outlined,
                ikonAktif: Icons.stars,
                label: 'Member',
              ),
              _itemMenu(
                nomor: 3,
                ikon: Icons.receipt_long_outlined,
                ikonAktif: Icons.receipt_long,
                label: 'Riwayat',
              ),
              _itemMenu(
                nomor: 4,
                ikon: Icons.account_circle_outlined,
                ikonAktif: Icons.account_circle,
                label: 'Profil',
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _header(),
      body: _halaman(),
      bottomNavigationBar: _navbar(),
    );
  }
}