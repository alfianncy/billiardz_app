import 'package:flutter/material.dart';
import '../../application/helpers/user_info.dart';
import '../../application/services/booking_service.dart';
import '../../application/services/table_service.dart';
import '../../domain/entities/table_entity.dart';
import '../providers/booking_notifier.dart';

class _BookingTableModel {
  final int id;
  final String code;
  final String name;
  final String categoryKey; // 'VIP Room', 'Regular 9ft', 'Snooker 12ft'
  final String badgeText;
  final String statusBadge;
  final String statusType; // 'available', 'occupied'
  final String? endTimeNote;
  final String description;
  final int pricePerHour;
  final String priceShortLabel;
  final List<String> specs;
  final bool hasTableGraphic;
  final int? ballA;
  final int? ballB;
  final int? ballC;
  final String roomSummary;

  const _BookingTableModel({
    required this.id,
    required this.code,
    required this.name,
    required this.categoryKey,
    required this.badgeText,
    required this.statusBadge,
    required this.statusType,
    this.endTimeNote,
    required this.description,
    required this.pricePerHour,
    required this.priceShortLabel,
    required this.specs,
    this.hasTableGraphic = false,
    this.ballA,
    this.ballB,
    this.ballC,
    required this.roomSummary,
  });
}

class BookingPage extends StatefulWidget {
  final BookingNotifier notifier;
  final int? initialTableId;
  final int? initialDurationHours;
  final String? initialTimeSlot;
  final VoidCallback? onBookingSuccess;

  const BookingPage({
    super.key,
    required this.notifier,
    this.initialTableId,
    this.initialDurationHours,
    this.initialTimeSlot,
    this.onBookingSuccess,
  });

  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  final BookingService _bookingService = BookingService();
  final TableService _tableService = TableService();

  List<_BookingTableModel> _apiTables = [];
  bool _isLoadingTables = false;
  bool _isSubmitting = false;
  String? _errorMessage;

  int _selectedDateIndex = 0;
  String _selectedCategory = 'Semua';
  int _selectedTableId = 1;
  int _durationHours = 2;
  String _selectedStartHour = '19:00';

  bool _addCueStick = true;
  bool _addFreeFlowSnack = false;

  static const Color _bgPage = Color(0xFFF6F7FC);
  static const Color _cardBg = Color(0xFFFFFFFF);
  static const Color _softSurface = Color(0xFFF0F2FA);
  static const Color _brandBlue = Color(0xFF0A14E6);
  static const Color _brandBlueSoft = Color(0xFFE7EAFA);
  static const Color _textPrimary = Color(0xFF111318);
  static const Color _textSecondary = Color(0xFF5D6475);
  static const Color _borderLight = Color(0xFFE3E7F2);
  static const Color _feltGreen = Color(0xFF063B1E);

  static const List<Map<String, String>> _dateItems = [
    {'top': 'HARI INI', 'day': '24', 'sub': 'Rab'},
    {'top': 'BESOK', 'day': '25', 'sub': 'Kam'},
    {'top': 'WEEKEND', 'day': '26', 'sub': 'Jum'},
    {'top': 'WEEKEND', 'day': '27', 'sub': 'Sab'},
    {'top': 'MINGGU', 'day': '28', 'sub': 'Min'},
  ];

  static const List<Map<String, String>> _slotHours = [
    {'time': '17:00', 'state': 'LEWAT'},
    {'time': '18:00', 'state': 'PENUH'},
    {'time': '19:00', 'state': 'DIPILIH'},
    {'time': '20:00', 'state': 'TERSEDIA'},
    {'time': '21:00', 'state': 'TERSEDIA'},
    {'time': '22:00', 'state': 'TERSEDIA'},
    {'time': '23:00', 'state': 'TERSEDIA'},
    {'time': '00:00', 'state': 'TERSEDIA'},
  ];

  static const List<_BookingTableModel> _fallbackTables = [
    _BookingTableModel(
      id: 1,
      code: 'VIP 01',
      name: 'Meja 01 • Rasson Ox 9ft',
      categoryKey: 'VIP Room',
      badgeText: 'VIP ROOM A',
      statusBadge: 'Tersedia',
      statusType: 'available',
      description: 'Ruang privat ber-AC dengan sofa mewah & karaoke system',
      pricePerHour: 85000,
      priceShortLabel: 'Rp 85rb',
      specs: ['Cloth Simonis 860 Blue', 'Aramith Pro Balls', 'Private Restroom'],
      hasTableGraphic: true,
      ballA: 1,
      ballB: 3,
      ballC: 8,
      roomSummary: 'VIP Room A',
    ),
    _BookingTableModel(
      id: 2,
      code: 'T-02',
      name: 'Meja 02 • Diamond Pro-Am 9ft',
      categoryKey: 'Regular 9ft',
      badgeText: 'REGULAR OPEN',
      statusBadge: 'Tersedia',
      statusType: 'available',
      description: 'Area tengah aula utama, pencahayaan turnamen tanpa bayangan',
      pricePerHour: 55000,
      priceShortLabel: 'Rp 55rb',
      specs: ['LED Tournament Lamp', 'Master Chalk Included', '9 Feet Standard'],
      hasTableGraphic: false,
      roomSummary: 'Regular Hall',
    ),
    _BookingTableModel(
      id: 3,
      code: 'T-03',
      name: 'Meja 03 • Min Table 9ft',
      categoryKey: 'Regular 9ft',
      badgeText: 'REGULAR OPEN',
      statusBadge: 'Sedang Digunakan',
      statusType: 'occupied',
      endTimeNote: 'Selesai 20:30 WIB',
      description: 'Sesi aktif berlangsung. Pilih jam setelah 20:30 WIB',
      pricePerHour: 50000,
      priceShortLabel: 'Rp 50rb',
      specs: ['9 Feet Standard', 'Scoreboard LED'],
      hasTableGraphic: false,
      roomSummary: 'Regular Hall',
    ),
    _BookingTableModel(
      id: 4,
      code: 'SNK-04',
      name: 'Meja 04 • Star Snooker 12ft',
      categoryKey: 'Snooker 12ft',
      badgeText: 'TOURNAMENT SNOOKER',
      statusBadge: 'Tersedia',
      statusType: 'available',
      description: 'Standar resmi World Snooker Championship dengan heated slate',
      pricePerHour: 110000,
      priceShortLabel: 'Rp 110rb',
      specs: ['Strachan 6811 Cloth', 'Steel Block Cushions', 'Precision Laser Level'],
      hasTableGraphic: false,
      roomSummary: 'Snooker Zone',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _durationHours = widget.initialDurationHours ?? 2;
    if (widget.initialTableId != null) {
      _selectedTableId = widget.initialTableId!;
    }
    if (widget.initialTimeSlot != null && widget.initialTimeSlot!.isNotEmpty) {
      final cleaned = widget.initialTimeSlot!.split(' ').first.trim();
      final match = _slotHours.any((s) => s['time'] == cleaned);
      if (match) {
        _selectedStartHour = cleaned;
      }
    }
    _fetchTablesFromApi();
  }

  List<_BookingTableModel> get _activeTables =>
      _apiTables.isNotEmpty ? _apiTables : _fallbackTables;

  Future<void> _fetchTablesFromApi() async {
    setState(() {
      _isLoadingTables = true;
      _errorMessage = null;
    });

    try {
      final List<Meja> items = await _tableService.getTables();
      final mapped = items.asMap().entries.map((entry) {
        return _mapMejaToBookingModel(entry.value, entry.key + 1);
      }).toList();

      if (!mounted) return;
      setState(() {
        _apiTables = mapped;
        if (mapped.isNotEmpty &&
            !mapped.any((t) => t.id == _selectedTableId)) {
          final firstAvailable = mapped.firstWhere(
            (t) => t.statusType == 'available',
            orElse: () => mapped.first,
          );
          _selectedTableId = firstAvailable.id;
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) {
        setState(() => _isLoadingTables = false);
      }
    }
  }

  _BookingTableModel _mapMejaToBookingModel(Meja meja, int fallbackIndex) {
    final dynamic dyn = meja;
    int id = fallbackIndex;
    try {
      final rawId = dyn.id ?? dyn.meja_id;
      if (rawId is int) {
        id = rawId;
      } else if (rawId != null) {
        id = int.tryParse(rawId.toString()) ?? fallbackIndex;
      }
    } catch (_) {}

    String rawName = 'Meja ${fallbackIndex.toString().padLeft(2, '0')}';
    try {
      final cand = dyn.nama_meja ?? dyn.nomor_meja ?? dyn.nama ?? dyn.name;
      if (cand != null && cand.toString().trim().isNotEmpty) {
        rawName = cand.toString().trim();
      }
    } catch (_) {}

    String rawCat = 'Regular';
    try {
      final cand = dyn.kategori ?? dyn.tipe ?? dyn.jenis;
      if (cand != null && cand.toString().trim().isNotEmpty) {
        rawCat = cand.toString().trim();
      }
    } catch (_) {}

    String rawStatus = 'tersedia';
    try {
      final cand = dyn.status;
      if (cand != null && cand.toString().trim().isNotEmpty) {
        rawStatus = cand.toString().trim();
      }
    } catch (_) {}

    int price = 60000;
    try {
      final cand =
          dyn.harga_per_jam ?? dyn.tarif_per_jam ?? dyn.tarif ?? dyn.harga;
      if (cand is int) {
        price = cand;
      } else if (cand is num) {
        price = cand.toInt();
      } else if (cand != null) {
        price = int.tryParse(cand.toString().replaceAll(RegExp(r'[^0-9]'), '')) ??
            60000;
      }
    } catch (_) {}

    final lowerCat = rawCat.toLowerCase();
    final isVip = lowerCat.contains('vip');
    final isSnooker = lowerCat.contains('snooker');
    final categoryKey =
        isVip ? 'VIP Room' : (isSnooker ? 'Snooker 12ft' : 'Regular 9ft');

    final lowerStatus = rawStatus.toLowerCase();
    final isOccupied = lowerStatus.contains('terpakai') ||
        lowerStatus.contains('booked') ||
        lowerStatus.contains('occupied') ||
        lowerStatus.contains('dipakai');

    final code = isVip
        ? 'VIP ${id.toString().padLeft(2, '0')}'
        : (isSnooker
            ? 'SNK-${id.toString().padLeft(2, '0')}'
            : 'T-${id.toString().padLeft(2, '0')}');

    final kRibuan = (price / 1000).round();

    return _BookingTableModel(
      id: id,
      code: code,
      name: rawName.contains('•') ? rawName : '$code • $rawName',
      categoryKey: categoryKey,
      badgeText: isVip
          ? 'VIP ROOM A'
          : (isSnooker ? 'TOURNAMENT SNOOKER' : 'REGULAR OPEN'),
      statusBadge: isOccupied ? 'Sedang Digunakan' : 'Tersedia',
      statusType: isOccupied ? 'occupied' : 'available',
      endTimeNote: isOccupied ? 'Selesai 20:30 WIB' : null,
      description: isVip
          ? 'Ruang privat ber-AC dengan sofa mewah & karaoke system'
          : (isSnooker
              ? 'Standar resmi World Snooker Championship dengan heated slate'
              : 'Area tengah aula utama, pencahayaan turnamen tanpa bayangan'),
      pricePerHour: price,
      priceShortLabel: 'Rp ${kRibuan}rb',
      specs: isVip
          ? const ['Cloth Simonis 860 Blue', 'Aramith Pro Balls', 'Private Restroom']
          : (isSnooker
              ? const ['Strachan 6811 Cloth', 'Steel Block Cushions', 'Precision Laser Level']
              : const ['LED Tournament Lamp', 'Master Chalk Included', '9 Feet Standard']),
      hasTableGraphic: isVip,
      ballA: 1,
      ballB: 3,
      ballC: 8,
      roomSummary: isVip ? 'VIP Room A' : (isSnooker ? 'Snooker Zone' : 'Regular Hall'),
    );
  }

  _BookingTableModel get _selectedTable {
    final list = _activeTables;
    return list.firstWhere(
      (t) => t.id == _selectedTableId,
      orElse: () => list.first,
    );
  }

  List<_BookingTableModel> get _filteredTables {
    final list = _activeTables;
    if (_selectedCategory == 'Semua') return list;
    return list.where((t) => t.categoryKey == _selectedCategory).toList();
  }

  String _formatRupiah(int amount) {
    final digits = amount.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) {
        buffer.write('.');
      }
      buffer.write(digits[i]);
    }
    return 'Rp ${buffer.toString()}';
  }

  String _computeEndTime() {
    final parts = _selectedStartHour.split(':');
    final startHour = int.tryParse(parts.first) ?? 19;
    final mins = parts.length > 1 ? parts[1] : '00';
    final endHour = (startHour + _durationHours) % 24;
    return '${endHour.toString().padLeft(2, '0')}:$mins';
  }

  int _rawSubtotal() {
    final tableCost = _selectedTable.pricePerHour * _durationHours;
    final addOns = (_addCueStick ? 15000 : 0) + (_addFreeFlowSnack ? 20000 : 0);
    return tableCost + addOns;
  }

  int _discountAmount() {
    if (_durationHours == 2) {
      return ((_selectedTable.pricePerHour * _durationHours) * 0.10).round();
    }
    return 0;
  }

  int _finalEstimate() {
    return (_rawSubtotal() - _discountAmount()).clamp(0, 999999999);
  }

  String _summarySubtitle() {
    final parts = <String>[
      '${_selectedTable.code.split(' ').first} ${_selectedTable.code.split(' ').last} ($_durationHours Jam)',
    ];
    if (_addCueStick) parts.add('Stick Ca...');
    if (_addFreeFlowSnack) parts.add('Free-Flow');
    return parts.join(' + ');
  }

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _submitBookingToApi() async {
    final table = _selectedTable;
    if (table.statusType == 'occupied') {
      _showSnack('Meja sedang digunakan, silakan pilih meja yang tersedia.');
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    final totalBayar = _finalEstimate();
    final addonsText = [
      if (_addCueStick) 'Sewa Cue Stick Custom Carbon (+Rp 15.000)',
      if (_addFreeFlowSnack) 'Paket Free-Flow Lemon Tea & Snack (+Rp 20.000)',
    ].join(', ');

    try {
      final dynamic service = _bookingService;
      await service.createBooking(
        userId: UserInfo.userId,
        mejaId: table.id,
        namaPemesan: 'Member',
        jamMulai: _selectedStartHour,
        durasiJam: _durationHours,
        totalHarga: totalBayar,
        metodePembayaran: 'QRIS',
        catatan: addonsText,
      );

      await widget.notifier.loadBookings(userId: UserInfo.userId);
      await _fetchTablesFromApi();

      if (!mounted) return;
      _showSnack('Booking ${table.name} berhasil dikirim ke server.');
      widget.onBookingSuccess?.call();
    } catch (e) {
      if (!mounted) return;
      final msg = e.toString().replaceFirst('Exception: ', '');
      setState(() => _errorMessage = msg);
      _showSnack('Gagal booking ke API: $msg');
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  Widget _buildOutletSummaryCard() {
    final all = _activeTables;
    final availableCount =
        all.where((t) => t.statusType == 'available').length;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _borderLight),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: _brandBlueSoft,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.storefront_outlined,
              color: _brandBlue,
              size: 18,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Billiardz Senayan, Lt. 3',
                  style: TextStyle(
                    color: _textPrimary,
                    fontSize: 16.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: _brandBlueSoft,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.circle, size: 6, color: _brandBlue),
                          SizedBox(width: 4),
                          Text(
                            '1.2 km',
                            style: TextStyle(
                              color: _brandBlue,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.access_time,
                      size: 13,
                      color: _textSecondary,
                    ),
                    const SizedBox(width: 3),
                    const Text(
                      'Buka sampai 02:00 WIB',
                      style: TextStyle(
                        color: _textSecondary,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '• $availableCount Meja Siap',
                      style: const TextStyle(
                        color: _brandBlue,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          OutlinedButton.icon(
            onPressed: _fetchTablesFromApi,
            icon: const Text(
              'Ganti',
              style: TextStyle(
                color: _brandBlue,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
            label: const Icon(
              Icons.swap_horiz,
              size: 15,
              color: _brandBlue,
            ),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              side: const BorderSide(color: _borderLight),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(Icons.calendar_today_outlined, size: 16, color: _brandBlue),
                SizedBox(width: 6),
                Text(
                  'Pilih Tanggal Main',
                  style: TextStyle(
                    color: _textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            Text(
              'Oktober 2024',
              style: TextStyle(
                color: _textSecondary,
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 76,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _dateItems.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final item = _dateItems[index];
              final selected = _selectedDateIndex == index;
              return GestureDetector(
                onTap: () => setState(() => _selectedDateIndex = index),
                child: Container(
                  width: 66,
                  decoration: BoxDecoration(
                    color: selected ? _brandBlue : _cardBg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: selected ? _brandBlue : _borderLight,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        item['top']!,
                        style: TextStyle(
                          color: selected ? Colors.white70 : _textSecondary,
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item['day']!,
                        style: TextStyle(
                          color: selected ? Colors.white : _textPrimary,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        item['sub']!,
                        style: TextStyle(
                          color: selected ? Colors.white70 : _textSecondary,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryFilter() {
    final all = _activeTables;
    final vipCount = all.where((t) => t.categoryKey == 'VIP Room').length;
    final regCount = all.where((t) => t.categoryKey == 'Regular 9ft').length;
    final snkCount = all.where((t) => t.categoryKey == 'Snooker 12ft').length;

    final chips = [
      {'key': 'Semua', 'label': 'Semua', 'count': '${all.length}'},
      {'key': 'VIP Room', 'label': 'VIP Room', 'count': '$vipCount'},
      {'key': 'Regular 9ft', 'label': 'Regular 9ft', 'count': '$regCount'},
      {'key': 'Snooker 12ft', 'label': 'Snooker 12ft', 'count': '$snkCount'},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(Icons.filter_alt_outlined, size: 16, color: _brandBlue),
                SizedBox(width: 6),
                Text(
                  'Kategori Meja',
                  style: TextStyle(
                    color: _textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            Row(
              children: [
                Icon(Icons.circle, size: 7, color: _brandBlue),
                SizedBox(width: 3),
                Text(
                  'Tersedia',
                  style: TextStyle(color: _textSecondary, fontSize: 10.5),
                ),
                SizedBox(width: 8),
                Icon(Icons.circle, size: 7, color: Color(0xFFCBD5E1)),
                SizedBox(width: 3),
                Text(
                  'Penuh',
                  style: TextStyle(color: _textSecondary, fontSize: 10.5),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: chips.map((chip) {
              final key = chip['key']!;
              final selected = _selectedCategory == key;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: GestureDetector(
                  onTap: () => setState(() => _selectedCategory = key),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: selected ? _brandBlue : _cardBg,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: selected ? _brandBlue : _borderLight,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          chip['label']!,
                          style: TextStyle(
                            color: selected ? Colors.white : _textPrimary,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: selected
                                ? Colors.white.withValues(alpha: 0.2)
                                : _softSurface,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            chip['count']!,
                            style: TextStyle(
                              color: selected ? Colors.white : _textSecondary,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildMiniPoolGraphic(_BookingTableModel table) {
    return Container(
      margin: const EdgeInsets.only(top: 12, bottom: 10),
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: _feltGreen,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF4A2511), width: 3),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Icon(Icons.circle, size: 10, color: Color(0xFF0A140F)),
          const Icon(Icons.circle, size: 10, color: Color(0xFF0A140F)),
          Row(
            children: [
              _buildBallToken('${table.ballA ?? 1}', const Color(0xFFFACC15), Colors.black),
              const SizedBox(width: 6),
              _buildBallToken('${table.ballB ?? 3}', const Color(0xFFEF4444), Colors.white),
              const SizedBox(width: 6),
              _buildBallToken('${table.ballC ?? 8}', const Color(0xFF111827), Colors.white),
              const SizedBox(width: 6),
              Container(
                width: 14,
                height: 14,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
          const Icon(Icons.circle, size: 10, color: Color(0xFF0A140F)),
          const Icon(Icons.circle, size: 10, color: Color(0xFF0A140F)),
        ],
      ),
    );
  }

  Widget _buildBallToken(String label, Color bg, Color fg) {
    return Container(
      width: 18,
      height: 18,
      decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
      alignment: Alignment.center,
      child: Text(
        label,
        style: TextStyle(color: fg, fontSize: 9.5, fontWeight: FontWeight.w800),
      ),
    );
  }

  Widget _buildTableSelectionCard(_BookingTableModel table) {
    final isSelected = table.id == _selectedTableId;
    final isOccupied = table.statusType == 'occupied';

    return GestureDetector(
      onTap: isOccupied
          ? null
          : () => setState(() => _selectedTableId = table.id),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFFF4F5FF)
              : (isOccupied ? const Color(0xFFF9FAFC) : _cardBg),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected ? _brandBlue : _borderLight,
            width: isSelected ? 1.8 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: _brandBlueSoft,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    table.badgeText,
                    style: const TextStyle(
                      color: _brandBlue,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: isOccupied ? const Color(0xFFFEE2E2) : _softSurface,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '• ${table.statusBadge}',
                    style: TextStyle(
                      color: isOccupied ? const Color(0xFFDC2626) : _brandBlue,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const Spacer(),
                if (table.endTimeNote != null)
                  Text(
                    table.endTimeNote!,
                    style: const TextStyle(
                      color: _textSecondary,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                    ),
                  )
                else
                  Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: isSelected ? _brandBlue : Colors.transparent,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected ? _brandBlue : const Color(0xFFCBD5E1),
                        width: 1.5,
                      ),
                    ),
                    child: isSelected
                        ? const Icon(Icons.check, size: 14, color: Colors.white)
                        : null,
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        table.name,
                        style: const TextStyle(
                          color: _textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        table.description,
                        style: const TextStyle(
                          color: _textSecondary,
                          fontSize: 11.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      table.priceShortLabel,
                      style: TextStyle(
                        color: isSelected ? _brandBlue : _textPrimary,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const Text(
                      '/ jam main',
                      style: TextStyle(color: _textSecondary, fontSize: 10.5),
                    ),
                  ],
                ),
              ],
            ),
            if (table.hasTableGraphic) _buildMiniPoolGraphic(table),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: table.specs
                  .map(
                    (spec) => Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: _cardBg,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: _borderLight),
                      ),
                      child: Text(
                        spec,
                        style: const TextStyle(
                          color: _textSecondary,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDurationAndSlotCard() {
    final table = _selectedTable;
    final endTime = _computeEndTime();

    final durationOptions = [
      {'hours': 1, 'title': '1 Jam', 'tag': 'Reguler'},
      {'hours': 2, 'title': '2 Jam', 'tag': 'Hemat 10%'},
      {'hours': 3, 'title': '3 Jam', 'tag': 'Free 1 Minuman'},
      {'hours': 4, 'title': 'Paket 4 Jam', 'tag': 'Paket Malam'},
    ];

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.schedule_outlined, size: 17, color: _brandBlue),
                  SizedBox(width: 6),
                  Text(
                    'Pilihan Durasi & Waktu Main',
                    style: TextStyle(
                      color: _textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _brandBlueSoft,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${table.code} Terpilih',
                  style: const TextStyle(
                    color: _brandBlue,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'DURASI BERMAIN',
            style: TextStyle(
              color: _textSecondary,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(height: 8),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              childAspectRatio: 2.75,
            ),
            itemCount: durationOptions.length,
            itemBuilder: (context, index) {
              final opt = durationOptions[index];
              final hours = opt['hours'] as int;
              final active = _durationHours == hours;
              final isDiscountBadge = opt['tag'] == 'Hemat 10%';

              return GestureDetector(
                onTap: () => setState(() => _durationHours = hours),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: active ? const Color(0xFFECEEFF) : _bgPage,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: active ? _brandBlue : _borderLight,
                      width: active ? 1.5 : 1,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        opt['title'] as String,
                        style: TextStyle(
                          color: active ? _brandBlue : _textPrimary,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: isDiscountBadge ? _brandBlue : Colors.white,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          opt['tag'] as String,
                          style: TextStyle(
                            color: isDiscountBadge ? Colors.white : _brandBlue,
                            fontSize: 9.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 14),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'MULAI JAM MAIN',
                style: TextStyle(
                  color: _textSecondary,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.4,
                ),
              ),
              Text(
                'Zona WIB (Jakarta)',
                style: TextStyle(color: _textSecondary, fontSize: 10.5),
              ),
            ],
          ),
          const SizedBox(height: 8),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              childAspectRatio: 1.55,
            ),
            itemCount: _slotHours.length,
            itemBuilder: (context, index) {
              final slot = _slotHours[index];
              final time = slot['time'] as String;
              final baseState = slot['state'] as String;
              final isPastOrFull = baseState == 'LEWAT' || baseState == 'PENUH';
              final isSelected = _selectedStartHour == time && !isPastOrFull;

              return GestureDetector(
                onTap: isPastOrFull
                    ? null
                    : () => setState(() => _selectedStartHour = time),
                child: Container(
                  decoration: BoxDecoration(
                    color: isSelected
                        ? _brandBlue
                        : (isPastOrFull ? const Color(0xFFF8FAFC) : _bgPage),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isSelected ? _brandBlue : _borderLight,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        time,
                        style: TextStyle(
                          color: isSelected
                              ? Colors.white
                              : (isPastOrFull
                                  ? const Color(0xFF94A3B8)
                                  : _textPrimary),
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        isSelected ? 'DIPILIH' : baseState,
                        style: TextStyle(
                          color: isSelected
                              ? Colors.white70
                              : (isPastOrFull
                                  ? const Color(0xFFCBD5E1)
                                  : _brandBlue),
                          fontSize: 8.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFF),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: _borderLight),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.verified_outlined,
                  size: 18,
                  color: _brandBlue,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Jadwal Sesi Terpilih:',
                        style: TextStyle(color: _textSecondary, fontSize: 10.5),
                      ),
                      Text(
                        '$_selectedStartHour - $endTime WIB ($_durationHours Jam Sesi)',
                        style: const TextStyle(
                          color: _textPrimary,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _brandBlueSoft,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    table.roomSummary,
                    style: const TextStyle(
                      color: _brandBlue,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddOnsCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.room_service_outlined, size: 17, color: _brandBlue),
                  SizedBox(width: 6),
                  Text(
                    'Pelengkap Sesi Permainan',
                    style: TextStyle(
                      color: _textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              Text(
                'Opsional',
                style: TextStyle(color: _textSecondary, fontSize: 11),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _buildAddonTile(
            checked: _addCueStick,
            onChanged: (v) => setState(() => _addCueStick = v ?? false),
            title: 'Sewa Cue Stick Custom Carbon',
            subtitle: 'Predator Revo shaft, presisi tembakan maksimal',
            priceLabel: '+Rp 15.000',
          ),
          const SizedBox(height: 8),
          _buildAddonTile(
            checked: _addFreeFlowSnack,
            onChanged: (v) => setState(() => _addFreeFlowSnack = v ?? false),
            title: 'Paket Free-Flow Lemon Tea & Snack',
            subtitle: 'Refill sepuasnya untuk 4 orang pemain',
            priceLabel: '+Rp 20.000',
          ),
        ],
      ),
    );
  }

  Widget _buildAddonTile({
    required bool checked,
    required ValueChanged<bool?> onChanged,
    required String title,
    required String subtitle,
    required String priceLabel,
  }) {
    return GestureDetector(
      onTap: () => onChanged(!checked),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: checked ? const Color(0xFFF4F5FF) : _bgPage,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: checked ? _brandBlue.withValues(alpha: 0.4) : _borderLight,
          ),
        ),
        child: Row(
          children: [
            Checkbox(
              value: checked,
              onChanged: onChanged,
              activeColor: _brandBlue,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: _textPrimary,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: _textSecondary,
                      fontSize: 10.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Text(
              priceLabel,
              style: const TextStyle(
                color: _brandBlue,
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPolicyBanner() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _borderLight),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, size: 16, color: _brandBlue),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'Meja otomatis ditahan selama 15 menit setelah waktu mulai. Pembatalan gratis s/d 1 jam sebelum sesi.',
              style: TextStyle(color: _textSecondary, fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomCheckoutBar() {
    final subtotal = _rawSubtotal();
    final discount = _discountAmount();
    final total = _finalEstimate();

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
      decoration: BoxDecoration(
        color: _cardBg,
        border: const Border(top: BorderSide(color: _borderLight)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    const Text(
                      'Total Estimasi',
                      style: TextStyle(color: _textSecondary, fontSize: 10.5),
                    ),
                    if (discount > 0) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: _brandBlueSoft,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'Hemat ${_formatRupiah(discount)}',
                          style: const TextStyle(
                            color: _brandBlue,
                            fontSize: 9.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      _formatRupiah(total),
                      style: const TextStyle(
                        color: _brandBlue,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (discount > 0) ...[
                      const SizedBox(width: 6),
                      Text(
                        _formatRupiah(subtotal),
                        style: const TextStyle(
                          color: _textSecondary,
                          fontSize: 11,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                    ],
                  ],
                ),
                Text(
                  _summarySubtitle(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: _textSecondary, fontSize: 10),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          ElevatedButton(
            onPressed: _isSubmitting ? null : _submitBookingToApi,
            style: ElevatedButton.styleFrom(
              backgroundColor: _brandBlue,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: _isSubmitting
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Lanjut Bayar',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(width: 6),
                      Icon(Icons.arrow_forward, size: 17),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final visibleTables = _filteredTables;

    return Column(
      children: [
        Expanded(
          child: RefreshIndicator(
            color: _brandBlue,
            backgroundColor: _cardBg,
            onRefresh: _fetchTablesFromApi,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 18),
              children: [
                _buildOutletSummaryCard(),
                if (_errorMessage != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    'Fallback data aktif: $_errorMessage',
                    style: const TextStyle(color: _textSecondary, fontSize: 10.5),
                  ),
                ],
                const SizedBox(height: 14),
                _buildDateSelector(),
                const SizedBox(height: 14),
                _buildCategoryFilter(),
                const SizedBox(height: 12),
                if (_isLoadingTables)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Center(
                      child: CircularProgressIndicator(color: _brandBlue),
                    ),
                  )
                else
                  ...visibleTables.map(_buildTableSelectionCard),
                const SizedBox(height: 4),
                _buildDurationAndSlotCard(),
                const SizedBox(height: 14),
                _buildAddOnsCard(),
                const SizedBox(height: 12),
                _buildPolicyBanner(),
              ],
            ),
          ),
        ),
        _buildBottomCheckoutBar(),
      ],
    );
  }
}