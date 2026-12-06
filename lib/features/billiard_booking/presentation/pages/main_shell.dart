import 'package:flutter/material.dart';
import '../providers/booking_notifier.dart';
import 'home_page.dart';
import 'booking_page.dart';
import 'membership_page.dart';
import 'history_page.dart';
import 'profile_page.dart';

class _NavItem {
  final String label;
  final IconData ikon;
  final IconData ikonAktif;
  const _NavItem(this.label, this.ikon, this.ikonAktif);
}

class MainShell extends StatefulWidget {
  /// 0 = Home, 1 = Booking, 2 = Member, 3 = Riwayat, 4 = Profil
  final int initialIndex;
  const MainShell({super.key, this.initialIndex = 0});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  static const Color _primary = Color(0xFF0A14E6);
  static const Color _teksNonaktif = Color(0xFF3A3A4A);
  static const Color _garis = Color(0xFFE9E7F5);

  static const List<_NavItem> _menu = [
    _NavItem('Home', Icons.home_outlined, Icons.home_rounded),
    _NavItem('Booking', Icons.table_restaurant_outlined,
        Icons.table_restaurant_rounded),
    _NavItem('Member', Icons.stars_outlined, Icons.stars_rounded),
    _NavItem('Riwayat', Icons.receipt_long_outlined,
        Icons.receipt_long_rounded),
    _NavItem('Profil', Icons.account_circle_outlined,
        Icons.account_circle_rounded),
  ];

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
      title: const Row(
        children: [
          Icon(Icons.sports_bar_rounded, color: _primary, size: 22),
          SizedBox(width: 8),
          Text('BILLIARDZ',
              style: TextStyle(
                  color: _primary,
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.5)),
        ],
      ),
      actions: [
        IconButton(
          onPressed: () {},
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
  // NAVBAR BAWAH
  // ------------------------------------------------------------
  Widget _navbar() {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: _garis)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            children: [
              for (int i = 0; i < _menu.length; i++) _itemNav(i),
            ],
          ),
        ),
      ),
    );
  }

  Widget _itemNav(int i) {
    final item = _menu[i];
    final aktif = _index == i;
    final warna = aktif ? _primary : _teksNonaktif;

    return Expanded(
      child: InkWell(
        onTap: () => _pindah(i),
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(aktif ? item.ikonAktif : item.ikon, color: warna, size: 26),
            const SizedBox(height: 4),
            Text(
              item.label,
              maxLines: 1,
              style: TextStyle(
                color: warna,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.6,
              ),
            ),
          ],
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