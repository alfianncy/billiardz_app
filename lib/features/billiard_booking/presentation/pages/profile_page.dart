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

  static const Color primary = Color(0xFF070CFF);
  static const Color background = Color(0xFFFBF8FF);
  static const Color cardColor = Color(0xFFEEECFC);
  static const Color textColor = Color(0xFF1A1B26);
  static const Color secondaryText = Color(0xFF656579);

  bool _notificationsEnabled = true;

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
      MaterialPageRoute(builder: (_) => const BookingPage()),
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
      MaterialPageRoute(builder: (_) => const LogoutConfirmationPage()),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, top: 22, bottom: 10),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.8,
          color: secondaryText,
        ),
      ),
    );
  }

  Widget _menuItem({
    required IconData icon,
    required String title,
    String? subtitle,
    VoidCallback? onTap,
    Widget? trailing,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
        decoration: const BoxDecoration(color: cardColor),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.75),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: primary, size: 21),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: textColor,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 12,
                        color: secondaryText,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            trailing ??
                const Icon(
                  Icons.chevron_right_rounded,
                  color: secondaryText,
                  size: 23,
                ),
          ],
        ),
      ),
    );
  }

  Widget _walletCard({
    required IconData icon,
    required String title,
    required String value,
    required String buttonText,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: secondaryText,
                    ),
                  ),
                ),
                Icon(icon, color: primary, size: 20),
              ],
            ),
            const SizedBox(height: 17),
            Text(
              value,
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              height: 38,
              child: ElevatedButton(
                onPressed: onTap,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(11),
                  ),
                ),
                child: Text(
                  buttonText,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statistic(String value, String label, {Color? valueColor}) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: valueColor ?? textColor,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 10,
              color: secondaryText,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userId = UserInfo.userId;
    final displayName = userId != null
        ? 'Member #$userId'
        : 'Pengguna Billiardz';

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        surfaceTintColor: background,
        elevation: 0,
        titleSpacing: 18,
        title: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: primary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.sports_bar_rounded, color: Colors.white),
            ),
            const SizedBox(width: 10),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Billiardz',
                  style: TextStyle(
                    color: textColor,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '● ARENA LOUNGE • LIVE',
                  style: TextStyle(
                    color: secondaryText,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () => _showMessage('Notifikasi Billiardz'),
            icon: const Icon(
              Icons.notifications_none_rounded,
              color: textColor,
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: CircleAvatar(
              radius: 17,
              backgroundColor: primary,
              child: const Icon(Icons.person, color: Colors.white, size: 19),
            ),
          ),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 25),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // PROFILE CARD
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFE9E7FF), Color(0xFFF0EDFF)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: primary.withValues(alpha: 0.08),
                    blurRadius: 12,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Stack(
                        children: [
                          CircleAvatar(
                            radius: 43,
                            backgroundColor: Colors.white,
                            child: const Icon(
                              Icons.person,
                              size: 48,
                              color: primary,
                            ),
                          ),
                          Positioned(
                            right: 0,
                            bottom: 0,
                            child: CircleAvatar(
                              radius: 15,
                              backgroundColor: primary,
                              child: const Icon(
                                Icons.camera_alt,
                                size: 16,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                      OutlinedButton.icon(
                        onPressed: () =>
                            _showMessage('Fitur edit profil belum tersedia.'),
                        icon: const Icon(Icons.edit, size: 15),
                        label: const Text('Edit Profil'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: textColor,
                          backgroundColor: Colors.white,
                          side: BorderSide.none,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 22),

                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 9,
                    children: [
                      Text(
                        displayName,
                        style: const TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                          color: textColor,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFDCDFFF),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'Member',
                          style: TextStyle(
                            color: Color(0xFF252B91),
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 7),

                  Text(
                    userId != null ? 'ID Member: $userId' : 'Sesi Aktif',
                    style: const TextStyle(color: secondaryText, fontSize: 13),
                  ),

                  const SizedBox(height: 20),

                  Container(
                    padding: const EdgeInsets.all(13),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.stars_rounded,
                          color: primary,
                          size: 26,
                        ),
                        const SizedBox(width: 9),
                        const Expanded(
                          child: Text(
                            'Billiardz Points',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: textColor,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () => _showMessage(
                            'Fitur penukaran hadiah belum tersedia.',
                          ),
                          child: const Text(
                            'Tukar Hadiah ›',
                            style: TextStyle(
                              color: primary,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // WALLET
            Row(
              children: [
                _walletCard(
                  icon: Icons.account_balance_wallet_outlined,
                  title: 'BILLIARDZ PAY',
                  value: 'Saldo',
                  buttonText: '⊕  Top Up',
                  onTap: () => _showMessage('Fitur Top Up belum tersedia.'),
                ),
                const SizedBox(width: 10),
                _walletCard(
                  icon: Icons.confirmation_number_outlined,
                  title: 'VOUCHER SAYA',
                  value: 'Voucher',
                  buttonText: 'Gunakan',
                  onTap: () => _showMessage('Fitur voucher belum tersedia.'),
                ),
              ],
            ),

            // STATISTICS
            _sectionTitle('Statistik Cueist'),

            Container(
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 8),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  _statistic('-', 'Total Main'),
                  _statistic('-', 'Win Rate', valueColor: primary),
                  _statistic('-', 'High Run'),
                  _statistic(
                    '-',
                    'Ranking',
                    valueColor: const Color(0xFF656DD3),
                  ),
                ],
              ),
            ),

            // EQUIPMENT
            _sectionTitle('Stick Pribadi & Perlengkapan'),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Icon(Icons.sports, color: primary, size: 25),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text(
                          'Perlengkapan Billiard',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: textColor,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () =>
                            _showMessage('Fitur perlengkapan belum tersedia.'),
                        child: const Text('Ubah Gear'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _menuItem(
                    icon: Icons.straighten,
                    title: 'Stick Pribadi',
                    subtitle: 'Belum ada data perlengkapan',
                    onTap: () => _showMessage('Informasi stick pribadi.'),
                  ),
                ],
              ),
            ),

            // ACTIVITY
            _sectionTitle('Aktivitas & Komunitas'),

            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Column(
                children: [
                  _menuItem(
                    icon: Icons.history_rounded,
                    title: 'Riwayat Booking & Invoice',
                    onTap: _openHistory,
                  ),
                  const Divider(height: 1, color: Colors.white),
                  _menuItem(
                    icon: Icons.emoji_events_outlined,
                    title: 'Turnamen & Sparring Saya',
                    subtitle: 'Lihat aktivitas turnamen',
                    onTap: () => _showMessage('Fitur turnamen belum tersedia.'),
                  ),
                  const Divider(height: 1, color: Colors.white),
                  _menuItem(
                    icon: Icons.groups_outlined,
                    title: 'Teman & Komunitas Billiard',
                    onTap: () =>
                        _showMessage('Fitur komunitas belum tersedia.'),
                  ),
                ],
              ),
            ),

            // PREFERENCES
            _sectionTitle('Preferensi Bermain & Arena'),

            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Column(
                children: [
                  _menuItem(
                    icon: Icons.location_on_outlined,
                    title: 'Home Arena Favorit',
                    subtitle: 'Billiardz Arena',
                    onTap: () => _showMessage('Pengaturan arena favorit.'),
                  ),
                  const Divider(height: 1, color: Colors.white),
                  _menuItem(
                    icon: Icons.table_restaurant_outlined,
                    title: 'Meja & Game Favorit',
                    subtitle: 'Atur preferensi permainan',
                    onTap: _openBooking,
                  ),
                  const Divider(height: 1, color: Colors.white),
                  _menuItem(
                    icon: Icons.notifications_active_outlined,
                    title: 'Notifikasi & Reminder Booking',
                    subtitle: 'Pengaturan pengingat',
                    trailing: Switch(
                      value: _notificationsEnabled,
                      activeThumbColor: primary,
                      onChanged: (value) {
                        setState(() {
                          _notificationsEnabled = value;
                        });
                      },
                    ),
                  ),
                ],
              ),
            ),

            // ACCOUNT
            _sectionTitle('Keamanan & Akun'),

            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: _menuItem(
                icon: Icons.translate_rounded,
                title: 'Bahasa & Tampilan',
                subtitle: 'Indonesia',
                onTap: () => _showMessage('Pengaturan bahasa dan tampilan.'),
              ),
            ),

            const SizedBox(height: 24),

            // LOGOUT
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton.icon(
                onPressed: _openLogout,
                icon: const Icon(Icons.logout_rounded),
                label: const Text(
                  'Keluar dari Akun',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFFDAD6),
                  foregroundColor: const Color(0xFF930002),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 22),

            const Center(
              child: Column(
                children: [
                  Text(
                    'BILLIARDZ ARENA',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                      color: secondaryText,
                    ),
                  ),
                  SizedBox(height: 5),
                  Text(
                    'Crafted for Masters of the Cue',
                    style: TextStyle(color: secondaryText, fontSize: 12),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 15),
          ],
        ),
      ),
    );
  }
}
