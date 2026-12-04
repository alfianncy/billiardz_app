import 'package:flutter/material.dart';
import '../../application/helpers/user_info.dart';
import '../providers/booking_notifier.dart';
import 'booking_page.dart';
import 'history_page.dart';
import 'logout_confirmation_page.dart';

class ProfilePage extends StatefulWidget {
  final BookingNotifier? notifier;

  const ProfilePage({super.key, this.notifier});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late final BookingNotifier _bookingNotifier;
  late final bool _ownsNotifier;

  @override
  void initState() {
    super.initState();
    _ownsNotifier = widget.notifier == null;
    _bookingNotifier = widget.notifier ?? BookingNotifier();
  }

  @override
  void dispose() {
    if (_ownsNotifier) {
      _bookingNotifier.dispose();
    }
    super.dispose();
  }

  void _openBooking() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BookingPage(notifier: _bookingNotifier),
      ),
    );
  }

  void _openHistory() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => HistoryPage(notifier: _bookingNotifier),
      ),
    );
  }

  void _openLogout() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const LogoutConfirmationPage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final displayName = UserInfo.userId != null
        ? 'Member #${UserInfo.userId}'
        : 'Pengguna Billiardz';
    final statusText =
        UserInfo.userId != null ? 'ID: ${UserInfo.userId}' : 'Sesi Aktif';

    return Scaffold(
      backgroundColor: const Color(0xFF0B0F17),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B0F17),
        title: const Text('Profil'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF111827),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF1E3A8A)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    displayName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    statusText,
                    style: const TextStyle(
                      color: Color(0xFF60A5FA),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2563EB),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: _openBooking,
              child: const Text('Booking Meja'),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: const BorderSide(color: Color(0xFF1E3A8A)),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: _openHistory,
              child: const Text('Riwayat Booking'),
            ),
            const Spacer(),
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF60A5FA),
                side: const BorderSide(color: Color(0xFF1E3A8A)),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: _openLogout,
              child: const Text('Keluar Akun'),
            ),
          ],
        ),
      ),
    );
  }
}