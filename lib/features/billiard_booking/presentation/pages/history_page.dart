import 'package:flutter/material.dart';
import '../../domain/entities/booking_entity.dart';
import '../../application/helpers/user_info.dart';
import '../providers/booking_notifier.dart';

class HistoryPage extends StatefulWidget {
  final BookingNotifier notifier;

  const HistoryPage({super.key, required this.notifier});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.notifier.loadBookings(userId: UserInfo.userId);
    });
  }

  Future<void> _handleDeleteBooking(BookingEntity item) async {
    final bookingId = item.id;
    if (bookingId == null) return;

    final success = await widget.notifier.removeBooking(
      bookingId,
      userId: UserInfo.userId,
    );
    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data booking berhasil dihapus.')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.notifier.errorMessage ?? 'Gagal menghapus booking.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.notifier,
      builder: (context, _) {
        final items = widget.notifier.bookings;

        return Scaffold(
          backgroundColor: const Color(0xFF0B0F17),
          appBar: AppBar(
            backgroundColor: const Color(0xFF0B0F17),
            title: const Text('Riwayat Booking'),
            actions: [
              IconButton(
                onPressed: () => widget.notifier.loadBookings(userId: UserInfo.userId),
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          body: widget.notifier.isLoading && items.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : items.isEmpty
                  ? const Center(
                      child: Text(
                        'Belum ada riwayat booking.',
                        style: TextStyle(color: Colors.white70),
                      ),
                    )
                  : ListView.builder(
                      itemCount: items.length,
                      itemBuilder: (context, index) {
                        final item = items[index];
                        return ListTile(
                          title: Text(
                            '${item.tableName} • ${item.durationHours} Jam',
                            style: const TextStyle(color: Colors.white),
                          ),
                          subtitle: Text(
                            'Status: ${item.status} • Rp ${item.totalPrice}',
                            style: const TextStyle(color: Colors.white70),
                          ),
                          trailing: IconButton(
                            icon: const Icon(
                              Icons.delete_outline,
                              color: Color(0xFF60A5FA),
                            ),
                            onPressed: () => _handleDeleteBooking(item),
                          ),
                        );
                      },
                    ),
        );
      },
    );
  }
}