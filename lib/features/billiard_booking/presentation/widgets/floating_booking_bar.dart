import 'package:flutter/material.dart';

/// Bar ringkasan yang melayang di bagian bawah halaman Home.
/// Menampilkan meja yang dipilih, jadwal + total harga, dan tombol "Lanjut".
///
/// Letakkan di: lib/features/billiard_booking/presentation/widgets/floating_booking_bar.dart
class FloatingBookingBar extends StatelessWidget {
  final String tableCode; // contoh: VIP 01
  final String tableName; // contoh: Meja 01 • Rasson Ox 9ft
  final String summaryText; // contoh: Mulai 19:30 WIB (2 Jam) • Rp 170.000
  final VoidCallback onNext;

  const FloatingBookingBar({
    super.key,
    required this.tableCode,
    required this.tableName,
    required this.summaryText,
    required this.onNext,
  });

  static const Color _brandBlue = Color(0xFF0A14E6);
  static const Color _textPrimary = Color(0xFF111318);
  static const Color _textSecondary = Color(0xFF5D6475);
  static const Color _borderLight = Color(0xFFE3E7F2);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _borderLight),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Kotak kode meja (VIP 01 menjadi dua baris)
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: _brandBlue,
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: Text(
              tableCode.replaceAll(' ', '\n'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w800,
                height: 1.1,
              ),
            ),
          ),
          const SizedBox(width: 10),
          // Nama meja dan ringkasan jadwal
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  tableName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: _textPrimary,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  summaryText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: _textSecondary,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          // Tombol Lanjut
          ElevatedButton(
            onPressed: onNext,
            style: ElevatedButton.styleFrom(
              backgroundColor: _brandBlue,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Lanjut',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                ),
                SizedBox(width: 4),
                Icon(Icons.arrow_forward, size: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }
}