import 'package:flutter/material.dart';
import '../providers/booking_notifier.dart';
import 'booking_page.dart';
import 'history_page.dart';

class MembershipPage extends StatefulWidget {
  final BookingNotifier? notifier;

  const MembershipPage({super.key, this.notifier});

  @override
  State<MembershipPage> createState() => _MembershipPageState();
}

class _MembershipPageState extends State<MembershipPage> {
  late final BookingNotifier _bookingNotifier;
  late final bool _ownsNotifier;
  String _selectedPlan = 'Regular Member';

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0F17),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B0F17),
        title: const Text('Membership Billiardz'),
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
                  const Text(
                    'Paket Aktif',
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _selectedPlan,
                    style: const TextStyle(
                      color: Color(0xFF3B82F6),
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selectedPlan,
              dropdownColor: const Color(0xFF111827),
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Pilih Paket Membership',
                labelStyle: const TextStyle(color: Colors.white70),
                filled: true,
                fillColor: const Color(0xFF111827),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Color(0xFF1E3A8A)),
                ),
              ),
              items: const [
                DropdownMenuItem(
                  value: 'Regular Member',
                  child: Text('Regular Member'),
                ),
                DropdownMenuItem(
                  value: 'Pro Blue Member',
                  child: Text('Pro Blue Member'),
                ),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() => _selectedPlan = value);
                }
              },
            ),
            const Spacer(),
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
              child: const Text('Lihat Riwayat Booking'),
            ),
          ],
        ),
      ),
    );
  }
}