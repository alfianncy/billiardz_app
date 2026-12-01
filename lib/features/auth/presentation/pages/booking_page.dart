import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

enum _TableStatus { available, soon, busy }

class _TableItem {
  final String id;
  final String name;
  final String category;
  final String badge;
  final String room;
  final String tag;
  final _TableStatus status;
  final String statusLabel;
  final String actionLabel;
  final String description;
  final List<String> features;
  final String size;
  final int price;

  const _TableItem({
    required this.id,
    required this.name,
    required this.category,
    required this.badge,
    required this.room,
    required this.tag,
    required this.status,
    required this.statusLabel,
    required this.actionLabel,
    required this.description,
    required this.features,
    required this.size,
    required this.price,
  });
}

class _MapTile {
  final String code;
  final String? tableId;
  final _TableStatus status;

  const _MapTile(this.code, this.tableId, this.status);
}

class BookingPage extends StatefulWidget {
  const BookingPage({super.key});

  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  static const int _durationHours = 2;
  static const int _availableCount = 10;
  static const int _soonCount = 2;
  static const int _busyCount = 2;
  static const Color _lavender = Color(0xFFEEF0FF);

  int _selectedDate = 0;
  int _selectedTime = 0;
  int _selectedCategory = 0;
  int _bottomNavIndex = 1;
  bool _isGrid = false;
  String _selectedTableId = '01';
  String _query = '';

  final List<String> _dayLabels = ['HARI INI', 'BESOK', 'LUSA'];
  final List<String> _dayDates = ['24 Okt', '25 Okt', '26 Okt'];
  final List<String> _dayInfo = ['10 Meja', '14 Meja', '12 Meja'];

  final List<String> _timeLabels = [
    'Main Sekarang (19:30)',
    '20:00 WIB',
    '21:00 WIB',
    '22:00 WIB',
  ];

  final List<String> _categoryLabels = [
    'Semua (14)',
    'VIP Room (4)',
    'Regular (6)',
    'Snooker (4)',
  ];
  final List<String> _categoryKeys = ['', 'VIP', 'REGULER', 'SNOOKER'];

  final List<_MapTile> _vipTiles = const [
    _MapTile('01', '01', _TableStatus.available),
    _MapTile('05', null, _TableStatus.available),
    _MapTile('06', null, _TableStatus.available),
    _MapTile('07', null, _TableStatus.busy),
  ];

  final List<_MapTile> _hallTiles = const [
    _MapTile('T-02', '02', _TableStatus.available),
    _MapTile('T-03', '03', _TableStatus.soon),
    _MapTile('SNK-04', '04', _TableStatus.available),
    _MapTile('T-08', null, _TableStatus.available),
    _MapTile('T-09', null, _TableStatus.available),
  ];

  final List<_TableItem> _tables = const [
    _TableItem(
      id: '01',
      name: 'Meja 01 • Rasson Ox 9ft',
      category: 'VIP',
      badge: 'VIP SUITE',
      room: 'VIP A',
      tag: 'IoT Ready',
      status: _TableStatus.available,
      statusLabel: 'Langsung Main',
      actionLabel: 'Pilih Meja Ini',
      description: 'Private Room A • Soundproof & Karaoke',
      features: ['Simonis 860 Blue', 'Aramith TV Pro', 'Private AC'],
      size: '9ft Pro',
      price: 85000,
    ),
    _TableItem(
      id: '02',
      name: 'Meja 02 • Brunswick Gold Crown',
      category: 'REGULER',
      badge: 'REGULER OPEN',
      room: 'REG',
      tag: 'Non-Smoking',
      status: _TableStatus.available,
      statusLabel: 'Lampu Siap Nyala',
      actionLabel: 'Pilih Meja Ini',
      description: 'Main Hall Center • Akses Dekat Barista',
      features: ['Simonis 860 Blue', 'Master Chalk', 'Scoreboard LED'],
      size: '9ft Classic',
      price: 60000,
    ),
    _TableItem(
      id: '03',
      name: 'Meja 03 • Diamond Pro-America',
      category: 'REGULER',
      badge: 'REGULER OPEN',
      room: 'REG',
      tag: '',
      status: _TableStatus.soon,
      statusLabel: 'Selesai 20:30 WIB (~18 mnt)',
      actionLabel: 'Antre Sesi 20:30',
      description: 'Arena Barat • Side Bench Lounger',
      features: ['Simonis 760', 'Aramith Premier', 'Carbon Cues Ready'],
      size: '9ft Pro',
      price: 55000,
    ),
    _TableItem(
      id: '04',
      name: 'Meja 04 • Star Tournament 12ft',
      category: 'SNOOKER',
      badge: 'SNOOKER 12FT',
      room: 'SNK',
      tag: 'Heated Slate ON',
      status: _TableStatus.available,
      statusLabel: 'Tersedia',
      actionLabel: 'Pilih Meja Ini',
      description: 'Khusus Snooker • Ruang Khusus Akustik',
      features: ['Strachan 6811', 'Steel Block Cushions', 'Extension Cues'],
      size: '12ft Star',
      price: 110000,
    ),
  ];

  // ---------- Helpers ----------

  _TableItem get _selectedTable =>
      _tables.firstWhere((t) => t.id == _selectedTableId);

  List<_TableItem> get _filteredTables {
    final key = _categoryKeys[_selectedCategory];
    final q = _query.trim().toLowerCase();
    return _tables.where((t) {
      final matchCategory = key.isEmpty || t.category == key;
      final matchQuery = q.isEmpty ||
          t.name.toLowerCase().contains(q) ||
          t.category.toLowerCase().contains(q) ||
          t.badge.toLowerCase().contains(q);
      return matchCategory && matchQuery;
    }).toList();
  }

  String get _startTimeText {
    if (_selectedTime == 0) return '19:30';
    return _timeLabels[_selectedTime].replaceAll(' WIB', '');
  }

  String _rupiah(int value) {
    final s = value.toString();
    final buf = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
      buf.write(s[i]);
    }
    return 'Rp ${buf.toString()}';
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(text)));
  }

  void _selectTable(_TableItem table) {
    if (table.status == _TableStatus.busy) {
      _showMessage('Meja sedang terisi');
      return;
    }
    setState(() => _selectedTableId = table.id);
  }

  void _selectFromMap(_MapTile tile) {
    if (tile.status == _TableStatus.busy) {
      _showMessage('Meja ${tile.code} sedang terisi');
      return;
    }
    final id = tile.tableId;
    if (id == null) {
      _showMessage('Data meja ${tile.code} belum tersedia di daftar');
      return;
    }
    setState(() => _selectedTableId = id);
  }

  // ---------- Build ----------

  @override
  Widget build(BuildContext context) {
    final tables = _filteredTables;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FC),
      appBar: _buildAppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildOutletCard(),
            const SizedBox(height: 20),
            _buildScheduleSection(),
            const SizedBox(height: 16),
            _buildCategoryRow(),
            const SizedBox(height: 16),
            _buildMapCard(),
            const SizedBox(height: 20),
            _buildTableListHeader(),
            const SizedBox(height: 10),
            if (tables.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(
                  child: Text(
                    'Meja tidak ditemukan',
                    style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                  ),
                ),
              )
            else if (_isGrid)
              _buildGridList(tables)
            else
              ...tables.map(_buildTableCard),
            const SizedBox(height: 4),
            _buildPromoBanner(),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildSelectionBar(),
            _buildBottomNav(),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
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
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'BILLIARDZ · Booking',
                style: TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Row(
                children: [
                  Icon(Icons.location_on, size: 10, color: AppTheme.primaryBlue),
                  SizedBox(width: 2),
                  Text(
                    'Billiardz Arena - Senayan',
                    style: TextStyle(color: AppTheme.primaryBlue, fontSize: 10),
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
    );
  }

  // ---------- Outlet ----------

  Widget _buildOutletCard() {
    const total = _availableCount + _soonCount + _busyCount;
    final percent = (_availableCount / total * 100).round();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _lavender,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.storefront_outlined, size: 14, color: AppTheme.primaryBlue),
                  SizedBox(width: 6),
                  Text(
                    'OUTLET AKTIF',
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryBlue,
                    ),
                  ),
                ],
              ),
              GestureDetector(
                onTap: () => _showMessage('Pilihan cabang belum tersedia'),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    children: [
                      Text(
                        'Ganti Cabang',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      Icon(Icons.keyboard_arrow_down, size: 14, color: AppTheme.textPrimary),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Senayan Arena Lt. 3',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          const Text(
            'Fairground SCBD Lot 14, Gelora, Jakarta Pusat',
            style: TextStyle(fontSize: 11, color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Flexible(
                child: Row(
                  children: [
                    Icon(Icons.circle, size: 8, color: AppTheme.primaryBlue),
                    SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        '10 dari 14 Meja Kosong',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppTheme.primaryBlue.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '$percent% Siap Main',
                  style: const TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryBlue,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: SizedBox(
              height: 6,
              child: Row(
                children: [
                  Expanded(
                    flex: _availableCount,
                    child: Container(color: AppTheme.primaryBlue),
                  ),
                  Expanded(
                    flex: _soonCount,
                    child: Container(color: AppTheme.primaryBlue.withValues(alpha: 0.35)),
                  ),
                  Expanded(
                    flex: _busyCount,
                    child: Container(color: Colors.grey.shade300),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 12,
            runSpacing: 4,
            children: [
              _legendDot(AppTheme.primaryBlue, '$_availableCount Tersedia'),
              _legendDot(AppTheme.primaryBlue.withValues(alpha: 0.35), '$_soonCount Hampir Selesai'),
              _legendDot(Colors.grey.shade400, '$_busyCount Terpakai'),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            onChanged: (v) => setState(() => _query = v),
            style: const TextStyle(fontSize: 12),
            decoration: InputDecoration(
              hintText: 'Cari meja (cth. Meja 01, VIP, Snooker)',
              hintStyle: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
              prefixIcon: const Icon(Icons.search, size: 20, color: AppTheme.textPrimary),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _legendDot(Color color, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.circle, size: 7, color: color),
        const SizedBox(width: 4),
        Text(
          text,
          style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary),
        ),
      ],
    );
  }

  // ---------- Jadwal ----------

  Widget _buildScheduleSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Jadwal Sesi Main',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
            ),
            Text(
              'WIB (Jakarta)',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryBlue,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 84,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _dayLabels.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) => _buildDateCard(index),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 40,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _timeLabels.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) => _buildPill(
              label: _timeLabels[index],
              selected: _selectedTime == index,
              icon: index == 0 ? Icons.bolt : null,
              onTap: () => setState(() => _selectedTime = index),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDateCard(int index) {
    final selected = _selectedDate == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedDate = index),
      child: Container(
        width: 108,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected ? AppTheme.primaryBlue : _lavender,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              _dayLabels[index],
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.bold,
                color: selected ? Colors.white70 : AppTheme.textSecondary,
              ),
            ),
            Text(
              _dayDates[index],
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: selected ? Colors.white : AppTheme.textPrimary,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: selected ? Colors.white.withValues(alpha: 0.2) : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                _dayInfo[index],
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                  color: selected ? Colors.white : AppTheme.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPill({
    required String label,
    required bool selected,
    required VoidCallback onTap,
    IconData? icon,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppTheme.primaryBlue : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? AppTheme.primaryBlue : AppTheme.borderSubtle,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 14, color: selected ? Colors.white : AppTheme.primaryBlue),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: selected ? Colors.white : AppTheme.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------- Kategori ----------

  Widget _buildCategoryRow() {
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 38,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _categoryLabels.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) => _buildPill(
                label: _categoryLabels[index],
                selected: _selectedCategory == index,
                onTap: () => setState(() => _selectedCategory = index),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: _lavender,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              _viewToggle(Icons.view_agenda_outlined, !_isGrid, () => setState(() => _isGrid = false)),
              _viewToggle(Icons.grid_view, _isGrid, () => setState(() => _isGrid = true)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _viewToggle(IconData icon, bool selected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          icon,
          size: 16,
          color: selected ? AppTheme.primaryBlue : AppTheme.textSecondary,
        ),
      ),
    );
  }

  // ---------- Denah ----------

  Widget _buildMapCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.map_outlined, size: 16, color: AppTheme.primaryBlue),
                  SizedBox(width: 6),
                  Text(
                    'Denah Arena Mini (Live)',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ],
              ),
              Text(
                'TAP MEJA',
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryBlue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFF5F6FB),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'VIP Private Suites',
                  style: TextStyle(fontSize: 10, color: AppTheme.textSecondary),
                ),
                const SizedBox(height: 6),
                Row(
                  children: _vipTiles.map((t) => Expanded(child: _buildTile(t, 56))).toList(),
                ),
                const SizedBox(height: 10),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Main Open Hall & Snooker',
                      style: TextStyle(fontSize: 10, color: AppTheme.textSecondary),
                    ),
                    Text(
                      'Pendant Lamp On',
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryBlue,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: _hallTiles.map((t) => Expanded(child: _buildTile(t, 40))).toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 12,
            runSpacing: 4,
            children: [
              _legendSquare(AppTheme.primaryBlue, 'Terpilih'),
              _legendSquare(AppTheme.primaryBlue.withValues(alpha: 0.15), 'Siap Main'),
              _legendSquare(const Color(0xFFE0E2F0), 'Antre (<20m)'),
              _legendSquare(Colors.grey.shade300, 'Terisi'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTile(_MapTile tile, double height) {
    final selected = tile.tableId != null && tile.tableId == _selectedTableId;

    Color bg;
    Color fg;
    if (selected) {
      bg = AppTheme.primaryBlue;
      fg = Colors.white;
    } else if (tile.status == _TableStatus.available) {
      bg = AppTheme.primaryBlue.withValues(alpha: 0.12);
      fg = AppTheme.primaryBlue;
    } else if (tile.status == _TableStatus.soon) {
      bg = const Color(0xFFE0E2F0);
      fg = AppTheme.textSecondary;
    } else {
      bg = Colors.grey.shade300;
      fg = Colors.grey.shade500;
    }

    return GestureDetector(
      onTap: () => _selectFromMap(tile),
      child: Container(
        height: height,
        margin: const EdgeInsets.symmetric(horizontal: 3),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              tile.code,
              style: TextStyle(
                fontSize: height > 50 ? 15 : 10,
                fontWeight: FontWeight.bold,
                color: fg,
              ),
            ),
            const SizedBox(height: 3),
            Icon(Icons.circle, size: 5, color: fg),
          ],
        ),
      ),
    );
  }

  Widget _legendSquare(Color color, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          text,
          style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary),
        ),
      ],
    );
  }

  // ---------- Daftar meja ----------

  Widget _buildTableListHeader() {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          'Daftar Meja Unggulan',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: AppTheme.textPrimary,
          ),
        ),
        Text(
          'Diurutkan: Tersedia Sekarang',
          style: TextStyle(fontSize: 10, color: AppTheme.textSecondary),
        ),
      ],
    );
  }

  Widget _buildTableImage(_TableItem t, {double? width, required double height}) {
    List<Color> colors;
    if (t.category == 'VIP') {
      colors = [const Color(0xFF1B3A6B), const Color(0xFF0B1B3A)];
    } else if (t.category == 'SNOOKER') {
      colors = [const Color(0xFF2E7D4F), const Color(0xFF0F3D26)];
    } else {
      colors = [const Color(0xFF8D5A3B), const Color(0xFF3E2415)];
    }

    // Ganti isi Container ini dengan Image.asset(...) bila foto meja sudah ada.
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
      ),
      child: Stack(
        children: [
          const Center(
            child: Icon(Icons.sports_bar, color: Colors.white24, size: 34),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 3),
              decoration: const BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(12)),
              ),
              child: Text(
                t.size,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusLabel(_TableItem t) {
    IconData icon;
    Color color;
    if (t.status == _TableStatus.available) {
      icon = Icons.circle;
      color = AppTheme.primaryBlue;
    } else if (t.status == _TableStatus.soon) {
      icon = Icons.timer_outlined;
      color = Colors.red;
    } else {
      icon = Icons.circle;
      color = Colors.grey;
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: icon == Icons.circle ? 7 : 11, color: color),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            t.statusLabel,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton(_TableItem t, bool selected, {bool expand = false}) {
    final isSoon = t.status == _TableStatus.soon;
    final label = selected ? 'Meja Terpilih' : t.actionLabel;
    IconData? icon;
    if (selected) {
      icon = Icons.check_circle_outline;
    } else if (isSoon) {
      icon = Icons.schedule;
    }

    final button = SizedBox(
      height: 36,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: selected ? AppTheme.primaryBlue : Colors.white,
          foregroundColor: selected ? Colors.white : AppTheme.textPrimary,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: BorderSide(
              color: selected ? AppTheme.primaryBlue : AppTheme.borderSubtle,
            ),
          ),
        ),
        onPressed: () => _selectTable(t),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 14),
              const SizedBox(width: 4),
            ],
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );

    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }

  Widget _buildTableCard(_TableItem t) {
    final selected = t.id == _selectedTableId;

    return GestureDetector(
      onTap: () => _selectTable(t),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? AppTheme.primaryBlue : AppTheme.borderSubtle,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      _buildBadge(t),
                      if (t.tag.isNotEmpty)
                        Text(
                          t.tag,
                          style: const TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(child: _buildStatusLabel(t)),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTableImage(t, width: 80, height: 80),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        t.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        t.description,
                        style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 4,
                        runSpacing: 4,
                        children: t.features
                            .map(
                              (f) => Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                                decoration: BoxDecoration(
                                  color: _lavender,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  f,
                                  style: const TextStyle(
                                    fontSize: 8,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F6FB),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Tarif Sesi',
                        style: TextStyle(fontSize: 9, color: AppTheme.textSecondary),
                      ),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            _rupiah(t.price),
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primaryBlue,
                            ),
                          ),
                          const SizedBox(width: 2),
                          const Padding(
                            padding: EdgeInsets.only(bottom: 2),
                            child: Text(
                              '/jam',
                              style: TextStyle(fontSize: 10, color: AppTheme.textSecondary),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  _buildActionButton(t, selected),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBadge(_TableItem t) {
    final isVip = t.category == 'VIP';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isVip ? AppTheme.primaryBlue : _lavender,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isVip) ...[
            const Icon(Icons.verified_outlined, size: 10, color: Colors.white),
            const SizedBox(width: 3),
          ],
          Text(
            t.badge,
            style: TextStyle(
              fontSize: 8,
              fontWeight: FontWeight.bold,
              color: isVip ? Colors.white : AppTheme.primaryBlue,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGridList(List<_TableItem> tables) {
    final width = (MediaQuery.of(context).size.width - 32 - 10) / 2;
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: tables.map((t) => _buildGridCard(t, width)).toList(),
    );
  }

  Widget _buildGridCard(_TableItem t, double width) {
    final selected = t.id == _selectedTableId;

    return GestureDetector(
      onTap: () => _selectTable(t),
      child: Container(
        width: width,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? AppTheme.primaryBlue : AppTheme.borderSubtle,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTableImage(t, width: double.infinity, height: 90),
            const SizedBox(height: 8),
            Text(
              t.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            _buildStatusLabel(t),
            const SizedBox(height: 6),
            Text(
              '${_rupiah(t.price)}/jam',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryBlue,
              ),
            ),
            const SizedBox(height: 8),
            _buildActionButton(t, selected, expand: true),
          ],
        ),
      ),
    );
  }

  Widget _buildPromoBanner() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _lavender,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.local_bar_outlined, size: 20, color: AppTheme.primaryBlue),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Free Welcome Mocktail',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Sesi booking 2+ jam dapat free snack lounge',
                  style: TextStyle(fontSize: 10, color: AppTheme.textSecondary),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, size: 18, color: AppTheme.textSecondary),
        ],
      ),
    );
  }

  // ---------- Bar bawah ----------

  Widget _buildSelectionBar() {
    final t = _selectedTable;
    final total = t.price * _durationHours;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, -4),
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
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryBlue,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        t.room,
                        style: const TextStyle(
                          fontSize: 8,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        t.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  'Mulai $_startTimeText WIB ($_durationHours Jam) • ${_rupiah(total)}',
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryBlue,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () {
              // TODO: kirim SubmitBookingRequested ke BookingBloc / buka halaman pembayaran
              _showMessage('Lanjut: ${t.name} • $_startTimeText WIB');
            },
            child: const Row(
              children: [
                Text('Lanjut', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                SizedBox(width: 6),
                Icon(Icons.arrow_forward, size: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(Icons.home_outlined, 'Home', 0),
          _buildNavItem(Icons.book_online_outlined, 'Booking', 1),
          _buildNavItem(Icons.star_outline, 'Member', 2),
          _buildNavItem(Icons.receipt_long_outlined, 'Riwayat', 3),
          _buildNavItem(Icons.person_outline, 'Profil', 4),
        ],
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, int index) {
    final selected = _bottomNavIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _bottomNavIndex = index),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 20,
            color: selected ? AppTheme.primaryBlue : AppTheme.textSecondary,
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 9,
              fontWeight: selected ? FontWeight.bold : FontWeight.normal,
              color: selected ? AppTheme.primaryBlue : AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}