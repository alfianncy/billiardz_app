import 'package:flutter/material.dart';
import '../providers/booking_notifier.dart';
import 'home_page.dart';
import 'booking_page.dart';
import 'membership_page.dart';
import 'history_page.dart';
import 'profile_page.dart';

class MainShell extends StatefulWidget {
  /// 0 = Home, 1 = Booking, 2 = Member, 3 = Riwayat, 4 = Profil
  final int initialIndex;
  const MainShell({super.key, this.initialIndex = 0});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  static const Color _primary = Color(0xFF0A14E6);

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
      title: Row(
        children: const [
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _header(),
      body: _halaman(),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFE7EAFA),
        onDestinationSelected: _pindah,
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home, color: _primary),
              label: 'Home'),
          NavigationDestination(
              icon: Icon(Icons.table_restaurant_outlined),
              selectedIcon: Icon(Icons.table_restaurant, color: _primary),
              label: 'Booking'),
          NavigationDestination(
              icon: Icon(Icons.workspace_premium_outlined),
              selectedIcon: Icon(Icons.workspace_premium, color: _primary),
              label: 'Member'),
          NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined),
              selectedIcon: Icon(Icons.receipt_long, color: _primary),
              label: 'Riwayat'),
          NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person, color: _primary),
              label: 'Profil'),
        ],
      ),
    );
  }
}