import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  int _selectedTabStatus = 1; // 0: Aktif, 1: Selesai, 2: Dibatalkan
  int _selectedFilterCategory = 0; // 0: Semua, 1: Bulan Ini
  int _bottomNavIndex = 3; // Tab Riwayat aktif di urutan ke-3

  final List<String> _statusTabs = ['Aktif (1)', 'Selesai (14)', 'Dibatalkan (2)'];
  final List<String> _categoryFilters = ['Semua (14)', 'Bulan Ini (6)'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppTheme.primaryBlue,
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Icon(Icons.sports_bar, color: Colors.white, size: 16),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Billiardz',
                  style: TextStyle(color: AppTheme.textPrimary, fontSize: 13, fontWeight: FontWeight.bold),
                ),
                Row(
                  children: [
                    const Icon(Icons.location_on, size: 10, color: AppTheme.primaryBlue),
                    const SizedBox(width: 2),
                    Text(
                      'Billiardz Arena - Senayan...',
                      style: TextStyle(color: AppTheme.textSecondary, fontSize: 10),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none, color: AppTheme.textPrimary, size: 20),
            onPressed: () {},
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: CircleAvatar(
              radius: 16,
              backgroundColor: AppTheme.primaryBlue,
              child: const Icon(Icons.person, color: Colors.white, size: 18),
            ),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'ARSIP TRANSAKSI',
                          style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: AppTheme.textSecondary),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'Riwayat & E-Receipt',
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.search, size: 20, color: AppTheme.textPrimary),
                          onPressed: () {},
                        ),
                        IconButton(
                          icon: const Icon(Icons.download_outlined, size: 20, color: AppTheme.textPrimary),
                          onPressed: () {},
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppTheme.cardColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.borderSubtle),
                  ),
                  child: Row(
                    children: List.generate(_statusTabs.length, (index) {
                      bool isSelected = _selectedTabStatus == index;
                      return Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _selectedTabStatus = index),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            decoration: BoxDecoration(
                              color: isSelected ? AppTheme.primaryBlue : Colors.transparent,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              _statusTabs[index],
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: isSelected ? Colors.white : AppTheme.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: List.generate(_categoryFilters.length, (index) {
                        bool isSelected = _selectedFilterCategory == index;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: ChoiceChip(
                            label: Text(_categoryFilters[index]),
                            selected: isSelected,
                            selectedColor: AppTheme.primaryBlue,
                            labelStyle: TextStyle(
                              color: isSelected ? Colors.white : AppTheme.textPrimary,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                            backgroundColor: AppTheme.cardColor,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            onSelected: (val) => setState(() => _selectedFilterCategory = index),
                          ),
                        );
                      }),
                    ),
                    const Text(
                      'Diurutkan: Terbaru',
                      style: TextStyle(fontSize: 10, color: AppTheme.textSecondary),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _buildHistoryCard(
                  dateStr: '23 Okt 2024 • 20:00 - 22:00 WIB',
                  status: 'Selesai',
                  tableName: 'Meja 02 • Brunswick Gold...',
                  price: 'Rp 120.000',
                  locationDesc: 'Billiardz Arena Senayan • Regular Table',
                  rating: '5.0',
                  review: '"Kain laken super licin, AC pas"',
                  primaryButtonText: 'Booking Lagi',
                  secondaryButtonText: 'Unduh E-Receipt',
                ),
                _buildHistoryCard(
                  dateStr: '20 Okt 2024 • 19:00 - 21:00 WIB',
                  status: 'Selesai',
                  tableName: 'Meja 01 • Rasson Ox VIP',
                  price: 'Rp 170.000',
                  locationDesc: 'VIP Room A • Billiardz Arena Senayan',
                  rating: '4.9',
                  review: '"Stick predator mantap"',
                  primaryButtonText: 'Booking Lagi',
                  secondaryButtonText: 'E-Receipt',
                ),
                _buildHistoryCard(
                  dateStr: '16 Okt 2024 • 15:00 - 18:00 WIB',
                  status: 'Selesai',
                  tableName: 'Meja 04 • Star Tournam...',
                  price: 'Rp 220.000',
                  locationDesc: 'Snooker Hall 12ft • 3 Jam Sesi',
                  rating: '',
                  review: '',
                  primaryButtonText: 'Booking Lagi',
                  secondaryButtonText: 'Lihat Invoice',
                ),
                _buildHistoryCard(
                  dateStr: '18 Okt 2024 • 16:30 WIB',
                  status: 'Selesai',
                  tableName: 'Meja 02 • Diamond Pro-A...',
                  price: 'Rp 82.500',
                  locationDesc: 'Billiardz Arena Pondok Indah • 1 Jam',
                  rating: '',
                  review: '',
                  primaryButtonText: 'Booking Ulang',
                  secondaryButtonText: 'Lihat Invoice',
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.cardColor,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppTheme.borderSubtle),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.headset_mic_outlined, size: 16, color: AppTheme.primaryBlue),
                      const SizedBox(width: 8),
                      Text(
                        'Kendala Meja? Hubungi Floor Manager via WhatsApp',
                        style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, -4))],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildBottomNavItem(Icons.home_outlined, 'Home', 0),
            _buildBottomNavItem(Icons.book_online_outlined, 'Booking', 1),
            _buildBottomNavItem(Icons.star_outline, 'Member', 2),
            _buildBottomNavItem(Icons.receipt_long, 'Riwayat', 3),
            _buildBottomNavItem(Icons.person_outline, 'Profil', 4),
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryCard({
    required String dateStr,
    required String status,
    required String tableName,
    required String price,
    required String locationDesc,
    required String rating,
    required String review,
    required String primaryButtonText,
    required String secondaryButtonText,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.calendar_today, size: 12, color: AppTheme.textSecondary),
                  const SizedBox(width: 6),
                  Text(dateStr, style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary)),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.circle, size: 6, color: Colors.green),
                    const SizedBox(width: 4),
                    Text(status, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.green)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tableName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppTheme.textPrimary)),
                    const SizedBox(height: 2),
                    Text(locationDesc, style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary)),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(price, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.primaryBlue)),
                  const Text('LUNAS', style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: AppTheme.primaryBlue)),
                ],
              ),
            ],
          ),
          if (rating.isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.star, size: 14, color: Colors.amber),
                const SizedBox(width: 4),
                Text(rating, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
                const SizedBox(width: 6),
                Text(review, style: const TextStyle(fontSize: 10, fontStyle: FontStyle.italic, color: AppTheme.textSecondary)),
              ],
            ),
          ],
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10.0),
            child: Divider(height: 1, color: AppTheme.borderSubtle),
          ),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 36,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      backgroundColor: AppTheme.cardColor,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      side: const BorderSide(color: AppTheme.borderSubtle),
                    ),
                    onPressed: () {},
                    child: Text(
                      secondaryButtonText,
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: SizedBox(
                  height: 36,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryBlue,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    onPressed: () {},
                    child: Text(
                      primaryButtonText,
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavItem(IconData icon, String label, int index) {
    bool isSelected = _bottomNavIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _bottomNavIndex = index),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 20, color: isSelected ? AppTheme.primaryBlue : AppTheme.textSecondary),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 9,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              color: isSelected ? AppTheme.primaryBlue : AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}