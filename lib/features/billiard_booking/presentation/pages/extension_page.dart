import 'package:flutter/material.dart';
import '../../domain/entities/booking_entity.dart';
import '../providers/booking_notifier.dart';

class ExtensionPage extends StatefulWidget {
  final BookingNotifier notifier;
  final BookingEntity currentBooking;

  const ExtensionPage({
    super.key,
    required this.notifier,
    required this.currentBooking,
  });

  @override
  State<ExtensionPage> createState() => _ExtensionPageState();
}

class _ExtensionPageState extends State<ExtensionPage> {
  int _extraHours = 1;
  static const int _pricePerHour = 45000;

  Future<void> _handleExtendBooking() async {
    final newDuration = widget.currentBooking.durasi_jam + _extraHours;
    final newTotalPrice =
        widget.currentBooking.total_harga + (_extraHours * _pricePerHour);

    final updated = widget.currentBooking.copyWith(
      durasi_jam: newDuration,
      total_harga: newTotalPrice,
      status: 'extended',
    );

    final success = await widget.notifier.editBooking(updated);
    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Durasi bermain berhasil diperpanjang.')),
      );
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.notifier.errorMessage ?? 'Gagal memperpanjang durasi.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.notifier,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: const Color(0xFF0B0F17),
          appBar: AppBar(
            backgroundColor: const Color(0xFF0B0F17),
            title: const Text('Perpanjang Waktu'),
          ),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Meja ID: ${widget.currentBooking.meja_id}',
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                ),
                const SizedBox(height: 8),
                Text(
                  'Tambah $_extraHours jam (+Rp ${_extraHours * _pricePerHour})',
                  style: const TextStyle(
                    color: Color(0xFF3B82F6),
                    fontSize: 16,
                  ),
                ),
                const Spacer(),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2563EB),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: widget.notifier.isLoading ? null : _handleExtendBooking,
                  child: widget.notifier.isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Simpan Perpanjangan'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}