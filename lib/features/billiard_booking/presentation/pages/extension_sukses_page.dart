import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/booking_entity.dart';
import '../providers/booking_notifier.dart';
import 'booking_page.dart';
import 'history_page.dart';

class ExtensionSuksesPage extends StatefulWidget {
  final BookingEntity? updatedBooking;
  final int additionalHours;
  final BookingNotifier? notifier;

  const ExtensionSuksesPage({
    super.key,
    this.updatedBooking,
    this.additionalHours = 1,
    this.notifier,
  });

  @override
  State<ExtensionSuksesPage> createState() => _ExtensionSuksesPageState();
}

class _ExtensionSuksesPageState extends State<ExtensionSuksesPage> {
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

  void _goToHistory() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => HistoryPage(notifier: _bookingNotifier),
      ),
    );
  }

  void _goToBooking() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => BookingPage(notifier: _bookingNotifier),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final booking = widget.updatedBooking;
    final tableTitle =
        booking?.tableName.isNotEmpty == true ? booking!.tableName : 'Meja Billiard';
    final durationText = booking != null
        ? '${booking.durationHours} jam (+${widget.additionalHours} jam)'
        : '+${widget.additionalHours} jam';
    final priceText =
        booking != null ? 'Rp ${booking.totalPrice}' : 'Perpanjangan Tercatat';

    return Scaffold(
      backgroundColor: const Color(0xFF0B0F17),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B0F17),
        automaticallyImplyLeading: false,
        title: const Text('Perpanjangan Berhasil'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(
              Icons.check_circle_rounded,
              size: 64,
              color: Color(0xFF3B82F6),
            ),
            const SizedBox(height: 16),
            const Text(
              'Durasi Berhasil Diperpanjang',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Waktu bermain meja kamu sudah diperbarui.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70, fontSize: 14),
            ),
            const SizedBox(height: 24),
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
                    tableTitle,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Total Durasi: $durationText',
                    style: const TextStyle(
                      color: Color(0xFF60A5FA),
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Total Biaya: $priceText',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2563EB),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: _goToHistory,
              child: const Text('Lihat Riwayat Booking'),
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
              onPressed: _goToBooking,
              child: const Text('Kembali ke Booking'),
            ),
          ],
        ),
      ),
    );
  }
}