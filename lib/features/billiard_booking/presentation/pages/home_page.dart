import 'package:flutter/material.dart';
import '../../application/helpers/user_info.dart';
import '../../application/services/table_service.dart';
import '../../domain/entities/table_entity.dart';
import '../providers/booking_notifier.dart';
import 'booking_page.dart';
import 'history_page.dart';
import '../widgets/floating_booking_bar.dart';

// ============================================================
// MODEL DATA (bentuk data yang dipakai halaman ini)
// ============================================================

/// Tiga kondisi sebuah meja.
enum StatusMeja { tersedia, hampirSelesai, terpakai }

/// Satu kartu tanggal pada "Jadwal Sesi Main".
class _HariJadwal {
  final String label; // contoh: HARI INI
  final String tanggal; // contoh: 24 Okt
  final String jumlahMeja; // contoh: 10 Meja

  const _HariJadwal(this.label, this.tanggal, this.jumlahMeja);
}

/// Satu meja billiard yang ditampilkan di layar.
class _ArenaTableItem {
  final int id;
  final String code; // contoh: VIP 01, T-02, SNK-04
  final String name;
  final String category; // 'VIP Room', 'Regular', atau 'Snooker'
  final String badgeText;
  final String subBadgeText;
  final String statusLabel;
  final StatusMeja status;
  final String specs;
  final List<String> tags;
  final int pricePerHour;
  final String sizeTag;
  final String roomSection; // 'VIP', 'HALL', atau 'SNOOKER'
  final IconData fallbackIcon;

  const _ArenaTableItem({
    required this.id,
    required this.code,
    required this.name,
    required this.category,
    required this.badgeText,
    required this.subBadgeText,
    required this.statusLabel,
    required this.status,
    required this.specs,
    required this.tags,
    required this.pricePerHour,
    required this.sizeTag,
    required this.roomSection,
    required this.fallbackIcon,
  });
}

// ============================================================
// HALAMAN HOME
// ============================================================

class HomePage extends StatefulWidget {
  // Notifier boleh dikirim dari luar (seperti referensi).
  // Kalau tidak dikirim, halaman ini membuat notifier sendiri.
  final BookingNotifier? notifier;
  final String? username;
  final String? member;

  const HomePage({
    super.key,
    this.notifier,
    this.username,
    this.member,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Notifier: dari luar kalau ada, kalau tidak buat sendiri.
  late final BookingNotifier _bookingNotifier;
  late final bool _notifierMilikSendiri;
  final TableService _tableService = TableService();
  final TextEditingController _searchCtrl = TextEditingController();

  // Data meja dari API. Kalau kosong, aplikasi memakai data cadangan (_fallbackTables).
  List<_ArenaTableItem> _apiTables = [];
  bool _isLoadingTables = false;
  String? _tableError;

  // Pilihan yang sedang aktif di layar.
  int _currentIndex = 0; // tab bawah yang aktif
  int _selectedDayIndex = 0;
  int _selectedSlotIndex = 0;
  String _selectedCategory = 'Semua';
  bool _isGridView = false;
  int _selectedTableId = 1;
  final int _durationHours = 2;

  // Warna.
  static const Color _bgPage = Color(0xFFF6F7FC);
  static const Color _cardBg = Color(0xFFFFFFFF);
  static const Color _softSurface = Color(0xFFF0F2FA);
  static const Color _brandBlue = Color(0xFF0A14E6);
  static const Color _brandBlueSoft = Color(0xFFE7EAFA);
  static const Color _textPrimary = Color(0xFF111318);
  static const Color _textSecondary = Color(0xFF5D6475);
  static const Color _borderLight = Color(0xFFE3E7F2);

  // Jadwal.
  static const List<_HariJadwal> _scheduleDays = [
    _HariJadwal('HARI INI', '24 Okt', '10 Meja'),
    _HariJadwal('BESOK', '25 Okt', '14 Meja'),
    _HariJadwal('LUSA', '26 Okt', '12 Meja'),
  ];

  // Teks pada tombol jam, dan jam mulainya (urutannya harus sama).
  static const List<String> _timeSlots = [
    'Main Sekarang (19:30)',
    '20:00 WIB',
    '21:00 WIB',
  ];
  static const List<String> _startTimes = ['19:30', '20:00', '21:00'];

  static const List<String> _categories = [
    'Semua',
    'VIP Room',
    'Regular',
    'Snooker',
  ];

  // Nama user dikirim lewat constructor HomePage(username: ...).
  String get _namaUser => widget.username ?? '';

  // Data cadangan kalau API belum bisa dipakai.
  static const List<_ArenaTableItem> _fallbackTables = [
    _ArenaTableItem(
      id: 1,
      code: 'VIP 01',
      name: 'Meja 01 • Rasson Ox 9ft',
      category: 'VIP Room',
      badgeText: 'VIP SUITE',
      subBadgeText: 'IoT Ready',
      statusLabel: 'Langsung Main',
      status: StatusMeja.tersedia,
      specs: 'Private Room A • Soundproof & Karaoke',
      tags: ['Simonis 860 Blue', 'Aramith TV Pro', 'Private AC'],
      pricePerHour: 85000,
      sizeTag: '9ft Pro',
      roomSection: 'VIP',
      fallbackIcon: Icons.workspace_premium_rounded,
    ),
    _ArenaTableItem(
      id: 2,
      code: 'T-02',
      name: 'Meja 02 • Brunswick Gold...',
      category: 'Regular',
      badgeText: 'REGULER OPEN',
      subBadgeText: 'Non-Smoking',
      statusLabel: 'Lampu Siap Nyala',
      status: StatusMeja.tersedia,
      specs: 'Main Hall Center • Akses Dekat Barista',
      tags: ['Simonis 860 Blue', 'Master Chalk', 'Scoreboard LED'],
      pricePerHour: 60000,
      sizeTag: '9ft Classic',
      roomSection: 'HALL',
      fallbackIcon: Icons.sports_bar_rounded,
    ),
    _ArenaTableItem(
      id: 3,
      code: 'T-03',
      name: 'Meja 03 • Diamond Pro-A...',
      category: 'Regular',
      badgeText: 'REGULER OPEN',
      subBadgeText: 'Selesai 20:30 WIB (~18 mnt)',
      statusLabel: 'Antre Sesi 20:30',
      status: StatusMeja.hampirSelesai,
      specs: 'Arena Barat • Side Bench Lounger',
      tags: ['Simonis 760', 'Aramith Premier', 'Carbon Cues Ready'],
      pricePerHour: 55000,
      sizeTag: '9ft Pro',
      roomSection: 'HALL',
      fallbackIcon: Icons.schedule_rounded,
    ),
    _ArenaTableItem(
      id: 4,
      code: 'SNK-04',
      name: 'Meja 04 • Star Tourname...',
      category: 'Snooker',
      badgeText: 'SNOOKER 12FT',
      subBadgeText: 'Heated Slate ON',
      statusLabel: 'Tersedia',
      status: StatusMeja.tersedia,
      specs: 'Khusus Snooker • Ruang Khusus Akustik',
      tags: ['Strachan 6811', 'Steel Block Cushions', 'Extension Cues'],
      pricePerHour: 110000,
      sizeTag: '12ft Star',
      roomSection: 'SNOOKER',
      fallbackIcon: Icons.grid_on_rounded,
    ),
    _ArenaTableItem(
      id: 5,
      code: 'VIP 05',
      name: 'Meja 05 • Rasson VIP Lounge',
      category: 'VIP Room',
      badgeText: 'VIP SUITE',
      subBadgeText: 'IoT Ready',
      statusLabel: 'Tersedia',
      status: StatusMeja.tersedia,
      specs: 'Private Room B • Sofa & Smart TV',
      tags: ['Simonis 860 Blue', 'Private AC'],
      pricePerHour: 85000,
      sizeTag: '9ft Pro',
      roomSection: 'VIP',
      fallbackIcon: Icons.workspace_premium_rounded,
    ),
    _ArenaTableItem(
      id: 6,
      code: 'VIP 06',
      name: 'Meja 06 • Brunswick VIP',
      category: 'VIP Room',
      badgeText: 'VIP SUITE',
      subBadgeText: 'IoT Ready',
      statusLabel: 'Tersedia',
      status: StatusMeja.tersedia,
      specs: 'Private Room C • Soundproof',
      tags: ['Simonis 860 Blue', 'Aramith TV Pro'],
      pricePerHour: 85000,
      sizeTag: '9ft Pro',
      roomSection: 'VIP',
      fallbackIcon: Icons.workspace_premium_rounded,
    ),
    _ArenaTableItem(
      id: 7,
      code: 'VIP 07',
      name: 'Meja 07 • Executive Suite',
      category: 'VIP Room',
      badgeText: 'VIP SUITE',
      subBadgeText: 'Terpakai',
      statusLabel: 'Terpakai',
      status: StatusMeja.terpakai,
      specs: 'Private Room D • Sedang Dimainkan',
      tags: ['Simonis 860 Blue', 'Private AC'],
      pricePerHour: 85000,
      sizeTag: '9ft Pro',
      roomSection: 'VIP',
      fallbackIcon: Icons.lock_outline,
    ),
    _ArenaTableItem(
      id: 8,
      code: 'T-08',
      name: 'Meja 08 • Open Hall East',
      category: 'Regular',
      badgeText: 'REGULER OPEN',
      subBadgeText: 'Non-Smoking',
      statusLabel: 'Tersedia',
      status: StatusMeja.tersedia,
      specs: 'Main Hall Timur • Dekat Lounge',
      tags: ['Simonis 860 Blue', 'Master Chalk'],
      pricePerHour: 60000,
      sizeTag: '9ft Classic',
      roomSection: 'HALL',
      fallbackIcon: Icons.sports_bar_rounded,
    ),
    _ArenaTableItem(
      id: 9,
      code: 'T-09',
      name: 'Meja 09 • Open Hall Corner',
      category: 'Regular',
      badgeText: 'REGULER OPEN',
      subBadgeText: 'Non-Smoking',
      statusLabel: 'Tersedia',
      status: StatusMeja.tersedia,
      specs: 'Main Hall Sudut • Pencahayaan Pro',
      tags: ['Simonis 860 Blue', 'Scoreboard LED'],
      pricePerHour: 60000,
      sizeTag: '9ft Classic',
      roomSection: 'HALL',
      fallbackIcon: Icons.sports_bar_rounded,
    ),
  ];

  // ============================================================
  // DATA: ambil dari API, ubah bentuk, filter
  // ============================================================

  /// Data yang dipakai layar: dari API kalau ada, kalau tidak data cadangan.
  List<_ArenaTableItem> get _activeTables =>
      _apiTables.isNotEmpty ? _apiTables : _fallbackTables;

  /// Meja yang sedang dipilih user.
  _ArenaTableItem get _selectedTable {
    final semua = _activeTables;
    for (final meja in semua) {
      if (meja.id == _selectedTableId) return meja;
    }
    return semua.first; // kalau tidak ketemu, pakai meja pertama
  }

  /// Daftar meja setelah disaring oleh kategori dan kolom pencarian.
  List<_ArenaTableItem> get _filteredTables {
    final kataKunci = _searchCtrl.text.trim().toLowerCase();

    return _activeTables.where((meja) {
      final cocokKategori =
          _selectedCategory == 'Semua' || meja.category == _selectedCategory;

      final cocokPencarian = kataKunci.isEmpty ||
          meja.name.toLowerCase().contains(kataKunci) ||
          meja.code.toLowerCase().contains(kataKunci) ||
          meja.category.toLowerCase().contains(kataKunci) ||
          meja.specs.toLowerCase().contains(kataKunci);

      return cocokKategori && cocokPencarian;
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    _notifierMilikSendiri = widget.notifier == null;
    _bookingNotifier = widget.notifier ?? BookingNotifier();
    _loadInitialData();
    _searchCtrl.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    // Hanya dibuang kalau notifier dibuat oleh halaman ini sendiri.
    if (_notifierMilikSendiri) {
      _bookingNotifier.dispose();
    }
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    await Future.wait([
      _loadTablesFromApi(),
      _bookingNotifier.loadBookings(userId: UserInfo.userId),
    ]);
  }

  Future<void> _loadTablesFromApi() async {
    setState(() {
      _isLoadingTables = true;
      _tableError = null;
    });

    try {
      final List<Meja> dataApi = await _tableService.getTables();

      // Ubah tiap data API menjadi bentuk yang dipakai layar.
      final hasil = <_ArenaTableItem>[];
      for (int i = 0; i < dataApi.length; i++) {
        hasil.add(_ubahMejaDariApi(dataApi[i], i + 1));
      }

      if (!mounted) return;
      setState(() {
        _apiTables = hasil;
        // Kalau meja yang dipilih tidak ada di data baru, pilih meja pertama.
        final masihAda = hasil.any((meja) => meja.id == _selectedTableId);
        if (hasil.isNotEmpty && !masihAda) {
          _selectedTableId = hasil.first.id;
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _tableError = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) {
        setState(() => _isLoadingTables = false);
      }
    }
  }

  /// Membaca teks dari objek API. Dicoba satu per satu nama field-nya.
  /// Kalau field tidak ada atau kosong, dipakai nilai [bawaan].
  String _bacaTeks(List<dynamic Function()> pembaca, String bawaan) {
    for (final baca in pembaca) {
      try {
        final nilai = baca();
        if (nilai != null && nilai.toString().trim().isNotEmpty) {
          return nilai.toString().trim();
        }
      } catch (_) {
        // Field ini tidak ada di objek, lanjut coba field berikutnya.
      }
    }
    return bawaan;
  }

  /// Sama seperti _bacaTeks, tetapi hasilnya angka (misalnya harga atau id).
  int _bacaAngka(List<dynamic Function()> pembaca, int bawaan) {
    for (final baca in pembaca) {
      try {
        final nilai = baca();
        if (nilai == null) continue;
        if (nilai is num) return nilai.toInt();

        final teks = nilai.toString().trim();
        final desimal = double.tryParse(teks);
        if (desimal != null) return desimal.toInt();

        // Buang huruf dan simbol, contoh: "Rp 60.000" menjadi 60000.
        final hanyaAngka = teks.replaceAll(RegExp(r'[^0-9]'), '');
        final hasil = int.tryParse(hanyaAngka);
        if (hasil != null) return hasil;
      } catch (_) {
        // Field ini tidak ada di objek, lanjut coba field berikutnya.
      }
    }
    return bawaan;
  }

  /// Mengubah teks status dari API menjadi StatusMeja.
  StatusMeja _tentukanStatus(String teks) {
    final s = teks.toLowerCase();
    if (s.contains('terpakai') ||
        s.contains('booked') ||
        s.contains('occupied') ||
        s.contains('dipakai')) {
      return StatusMeja.terpakai;
    }
    if (s.contains('antre') || s.contains('hampir') || s.contains('soon')) {
      return StatusMeja.hampirSelesai;
    }
    return StatusMeja.tersedia;
  }

  /// Teks status yang ditampilkan di kartu.
  String _labelStatus(StatusMeja status) {
    if (status == StatusMeja.terpakai) return 'Terpakai';
    if (status == StatusMeja.hampirSelesai) return 'Antre Sesi';
    return 'Langsung Main';
  }

  /// Mengubah satu data Meja dari API menjadi _ArenaTableItem.
  _ArenaTableItem _ubahMejaDariApi(Meja meja, int urutan) {
    // "dynamic" dipakai supaya kita bisa mencoba beberapa nama field
    // tanpa harus tahu persis isi class Meja.
    final dynamic data = meja;

    final id = _bacaAngka([() => data.id, () => data.meja_id], urutan);

    final nama = _bacaTeks(
      [
        () => data.nama_meja,
        () => data.nomor_meja,
        () => data.nama,
        () => data.name,
      ],
      'Meja ${urutan.toString().padLeft(2, '0')}',
    );

    final kategoriApi = _bacaTeks(
      [() => data.kategori, () => data.tipe, () => data.jenis],
      'Regular',
    );

    final statusApi = _bacaTeks([() => data.status], 'tersedia');

    final harga = _bacaAngka(
      [
        () => data.harga_per_jam,
        () => data.tarif_per_jam,
        () => data.tarif,
        () => data.harga,
      ],
      60000,
    );

    // Tentukan jenis meja dari teks kategori.
    final kategoriKecil = kategoriApi.toLowerCase();
    final isVip = kategoriKecil.contains('vip');
    final isSnooker = kategoriKecil.contains('snooker');

    final nomor = id.toString().padLeft(2, '0');
    final status = _tentukanStatus(statusApi);

    String kategori = 'Regular';
    String kode = 'T-$nomor';
    String badge = 'REGULER OPEN';
    String bagian = 'HALL';
    String ukuran = '9ft Pro';
    IconData ikon = Icons.sports_bar_rounded;
    List<String> tag = ['Simonis 860 Blue', 'Master Chalk'];

    if (isVip) {
      kategori = 'VIP Room';
      kode = 'VIP $nomor';
      badge = 'VIP SUITE';
      bagian = 'VIP';
      ikon = Icons.workspace_premium_rounded;
      tag = ['Simonis 860 Blue', 'Private AC'];
    } else if (isSnooker) {
      kategori = 'Snooker';
      kode = 'SNK-$nomor';
      badge = 'SNOOKER 12FT';
      bagian = 'SNOOKER';
      ukuran = '12ft Star';
      ikon = Icons.grid_on_rounded;
    }

    return _ArenaTableItem(
      id: id,
      code: kode,
      name: nama.contains('•') ? nama : '$kode • $nama',
      category: kategori,
      badgeText: badge,
      subBadgeText: isVip ? 'IoT Ready' : 'Non-Smoking',
      statusLabel: _labelStatus(status),
      status: status,
      specs: 'Senayan Arena Lt. 3 • $kategori',
      tags: tag,
      pricePerHour: harga,
      sizeTag: ukuran,
      roomSection: bagian,
      fallbackIcon: ikon,
    );
  }

  // ============================================================
  // FUNGSI BANTU
  // ============================================================

  /// Mengubah angka menjadi format rupiah. Contoh: 85000 menjadi "Rp 85.000".
  String _formatRupiah(int jumlah) {
    final digit = jumlah.toString();
    final hasil = StringBuffer();
    for (int i = 0; i < digit.length; i++) {
      // Beri titik setiap 3 angka dari belakang.
      if (i > 0 && (digit.length - i) % 3 == 0) {
        hasil.write('.');
      }
      hasil.write(digit[i]);
    }
    return 'Rp ${hasil.toString()}';
  }

  void _showSnack(String pesan) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(pesan), behavior: SnackBarBehavior.floating),
    );
  }

  /// Dipanggil saat user menekan sebuah meja (di denah atau di daftar).
  void _pilihMeja(_ArenaTableItem meja) {
    if (meja.status == StatusMeja.terpakai) {
      _showSnack('${meja.name} sedang terpakai');
      return;
    }
    setState(() => _selectedTableId = meja.id);
  }

  Color _warnaStatus(StatusMeja status) {
    return status == StatusMeja.tersedia ? _brandBlue : _textSecondary;
  }

  /// Label kecil berwarna (dipakai untuk badge dan tag).
  Widget _labelKecil(
    String teks, {
    required Color warnaLatar,
    required Color warnaTeks,
    double ukuran = 10,
    FontWeight berat = FontWeight.w700,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: warnaLatar,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        teks,
        style: TextStyle(color: warnaTeks, fontSize: ukuran, fontWeight: berat),
      ),
    );
  }

  // ============================================================
  // BAGIAN TAMPILAN
  // ============================================================

  // ---------- Header atas (nama aplikasi + tombol akun) ----------
  Widget _buildTopHeader() {
    final adaNama = _namaUser.isNotEmpty;
    final jumlahBooking = _bookingNotifier.bookings.length;

    return Container(
      color: _cardBg,
      padding: const EdgeInsets.fromLTRB(16, 6, 8, 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Row(
            children: [
              Icon(Icons.sports_bar_rounded, color: _brandBlue, size: 18),
              SizedBox(width: 8),
              Text(
                'BILLIARDZ',
                style: TextStyle(
                  color: _brandBlue,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.4,
                ),
              ),
            ],
          ),
          Row(
            children: [
              // Lonceng: angka di atasnya = jumlah booking tersimpan.
              IconButton(
                onPressed: () => _showSnack('Total booking tersimpan: $jumlahBooking'),
                icon: Badge(
                  isLabelVisible: jumlahBooking > 0,
                  label: Text('$jumlahBooking'),
                  child: const Icon(
                    Icons.notifications_none_rounded,
                    color: _textPrimary,
                    size: 22,
                  ),
                ),
              ),
              // Tombol akun: buka tab Profil.
              TextButton.icon(
                onPressed: () => setState(() => _currentIndex = 4),
                icon: Icon(
                  adaNama ? Icons.person : Icons.login,
                  size: 16,
                  color: _brandBlue,
                ),
                label: Text(
                  adaNama ? _namaUser : 'Login',
                  style: const TextStyle(
                    color: _brandBlue,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ---------- Sapaan + meja yang sedang dipilih ----------
  Widget _buildGreetingSection() {
    final meja = _selectedTable;
    final mejaSiap = meja.status == StatusMeja.tersedia;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _namaUser.isNotEmpty ? 'Halo, $_namaUser!' : 'Selamat Datang!',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: _textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                'Pilih meja dan jadwal, lalu booking langsung dari HP.',
                style: TextStyle(fontSize: 12, color: _textSecondary),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        // Chip: meja yang sedang dipilih (hijau = siap, kuning = antre/terpakai)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: mejaSiap ? const Color(0xFFE6F4EA) : const Color(0xFFFFF3CD),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                mejaSiap ? Icons.check_circle : Icons.schedule,
                size: 14,
                color: mejaSiap ? Colors.green[800] : Colors.amber[900],
              ),
              const SizedBox(width: 6),
              Text(
                'Meja ${meja.code}',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: _textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ---------- Kartu outlet ----------
  Widget _buildOutletCard() {
    final semua = _activeTables;
    final total = semua.length;
    final jumlahTersedia =
        semua.where((m) => m.status == StatusMeja.tersedia).length;
    final jumlahHampir =
        semua.where((m) => m.status == StatusMeja.hampirSelesai).length;
    final jumlahTerpakai =
        semua.where((m) => m.status == StatusMeja.terpakai).length;

    // Persentase meja yang siap main (0.0 sampai 1.0).
    final rasio = total == 0 ? 0.0 : jumlahTersedia / total;
    final persen = (rasio * 100).round();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.storefront_outlined, size: 15, color: _brandBlue),
              const SizedBox(width: 6),
              const Text(
                'OUTLET AKTIF',
                style: TextStyle(
                  color: _brandBlue,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                ),
              ),
              const Spacer(),
              OutlinedButton(
                onPressed: _loadTablesFromApi,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  side: const BorderSide(color: _borderLight),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Ganti Cabang',
                      style: TextStyle(
                        color: _brandBlue,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Icon(Icons.keyboard_arrow_down_rounded, size: 16, color: _brandBlue),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'Senayan Arena Lt. 3',
            style: TextStyle(color: _textPrimary, fontSize: 20, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 2),
          const Text(
            'Fairground SCBD Lot 14, Gelora, Jakarta Pusat',
            style: TextStyle(color: _textSecondary, fontSize: 12),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '• $jumlahTersedia dari $total Meja Kosong',
                style: const TextStyle(
                  color: _textPrimary,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              _labelKecil(
                '$persen% Siap Main',
                warnaLatar: _brandBlueSoft,
                warnaTeks: _brandBlue,
                ukuran: 11,
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: rasio.clamp(0.0, 1.0),
              minHeight: 6,
              backgroundColor: _softSurface,
              valueColor: const AlwaysStoppedAnimation<Color>(_brandBlue),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 14,
            runSpacing: 4,
            children: [
              Text(
                '• $jumlahTersedia Tersedia',
                style: const TextStyle(color: _brandBlue, fontSize: 11, fontWeight: FontWeight.w600),
              ),
              Text(
                '• $jumlahHampir Hampir Selesai',
                style: const TextStyle(color: _textSecondary, fontSize: 11, fontWeight: FontWeight.w600),
              ),
              Text(
                '• $jumlahTerpakai Terpakai',
                style: const TextStyle(color: _textSecondary, fontSize: 11, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          if (_tableError != null) ...[
            const SizedBox(height: 8),
            Text(
              'Mode cadangan lokal aktif: $_tableError',
              style: const TextStyle(color: _textSecondary, fontSize: 11),
            ),
          ],
          const SizedBox(height: 12),
          TextField(
            controller: _searchCtrl,
            style: const TextStyle(color: _textPrimary, fontSize: 13),
            decoration: InputDecoration(
              hintText: 'Cari meja (cth. Meja 01, VIP, Snooker)',
              hintStyle: const TextStyle(color: _textSecondary, fontSize: 12.5),
              prefixIcon: const Icon(Icons.search, color: _textSecondary, size: 20),
              suffixIcon: _searchCtrl.text.isEmpty
                  ? null
                  : IconButton(
                      onPressed: () => _searchCtrl.clear(),
                      icon: const Icon(Icons.close, size: 18),
                    ),
              filled: true,
              fillColor: _bgPage,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: _borderLight),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: _borderLight),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: _brandBlue, width: 1.4),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------- Jadwal sesi main ----------
  Widget _buildScheduleSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Jadwal Sesi Main',
              style: TextStyle(color: _textPrimary, fontSize: 15, fontWeight: FontWeight.w800),
            ),
            Text(
              'WIB (Jakarta)',
              style: TextStyle(color: _textSecondary, fontSize: 11.5, fontWeight: FontWeight.w600),
            ),
          ],
        ),
        const SizedBox(height: 10),
        // Tiga kartu tanggal
        Row(
          children: List.generate(_scheduleDays.length, (index) {
            final hari = _scheduleDays[index];
            final dipilih = _selectedDayIndex == index;
            final adalahTerakhir = index == _scheduleDays.length - 1;

            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: adalahTerakhir ? 0 : 8),
                child: GestureDetector(
                  onTap: () => setState(() => _selectedDayIndex = index),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                    decoration: BoxDecoration(
                      color: dipilih ? _brandBlue : _cardBg,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: dipilih ? _brandBlue : _borderLight),
                    ),
                    child: Column(
                      children: [
                        Text(
                          hari.label,
                          style: TextStyle(
                            color: dipilih ? Colors.white70 : _textSecondary,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          hari.tanggal,
                          style: TextStyle(
                            color: dipilih ? Colors.white : _textPrimary,
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        _labelKecil(
                          hari.jumlahMeja,
                          warnaLatar: dipilih
                              ? Colors.white.withValues(alpha: 0.18)
                              : _softSurface,
                          warnaTeks: dipilih ? Colors.white : _brandBlue,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 10),
        // Tombol jam
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: List.generate(_timeSlots.length, (index) {
              final dipilih = _selectedSlotIndex == index;

              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: GestureDetector(
                  onTap: () => setState(() => _selectedSlotIndex = index),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                    decoration: BoxDecoration(
                      color: dipilih ? _brandBlue : _cardBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: dipilih ? _brandBlue : _borderLight),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Ikon petir hanya untuk "Main Sekarang"
                        if (index == 0) ...[
                          Icon(
                            Icons.bolt_rounded,
                            size: 15,
                            color: dipilih ? Colors.white : _brandBlue,
                          ),
                          const SizedBox(width: 4),
                        ],
                        Text(
                          _timeSlots[index],
                          style: TextStyle(
                            color: dipilih ? Colors.white : _textPrimary,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }

  // ---------- Filter kategori ----------
  Widget _buildFilterRow() {
    return Row(
      children: [
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _categories.map((kategori) {
                final dipilih = _selectedCategory == kategori;
                final teks =
                    kategori == 'Semua' ? 'Semua (${_activeTables.length})' : kategori;

                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedCategory = kategori),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: dipilih ? _brandBlue : _cardBg,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: dipilih ? _brandBlue : _borderLight),
                      ),
                      child: Text(
                        teks,
                        style: TextStyle(
                          color: dipilih ? Colors.white : _textPrimary,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
        const SizedBox(width: 8),
        // Tombol ganti tampilan: daftar atau grid
        Container(
          decoration: BoxDecoration(
            color: _cardBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _borderLight),
          ),
          child: Row(
            children: [
              IconButton(
                onPressed: () => setState(() => _isGridView = false),
                constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
                padding: EdgeInsets.zero,
                icon: Icon(
                  Icons.view_agenda_outlined,
                  size: 18,
                  color: !_isGridView ? _brandBlue : _textSecondary,
                ),
              ),
              IconButton(
                onPressed: () => setState(() => _isGridView = true),
                constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
                padding: EdgeInsets.zero,
                icon: Icon(
                  Icons.grid_view_rounded,
                  size: 18,
                  color: _isGridView ? _brandBlue : _textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ---------- Denah arena ----------
  Widget _buildArenaMapCard() {
    final semua = _activeTables;
    final mejaVip = semua.where((m) => m.roomSection == 'VIP').toList();
    final mejaHall = semua.where((m) => m.roomSection != 'VIP').toList();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(20),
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
                  Icon(Icons.map_outlined, size: 17, color: _brandBlue),
                  SizedBox(width: 6),
                  Text(
                    'Denah Arena Mini (Live)',
                    style: TextStyle(color: _textPrimary, fontSize: 14.5, fontWeight: FontWeight.w800),
                  ),
                ],
              ),
              Text(
                'TAP MEJA',
                style: TextStyle(
                  color: _textSecondary,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.4,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _bgPage,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: _borderLight),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'VIP Private Suites',
                  style: TextStyle(color: _textSecondary, fontSize: 11, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: mejaVip.map(_buildKotakDenah).toList(),
                ),
                const SizedBox(height: 12),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Main Open Hall & Snooker',
                      style: TextStyle(color: _textSecondary, fontSize: 11, fontWeight: FontWeight.w600),
                    ),
                    Text(
                      'Pendant Lamp On',
                      style: TextStyle(color: _brandBlue, fontSize: 10.5, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: mejaHall.map(_buildKotakDenah).toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 12,
            runSpacing: 6,
            children: [
              _legendaDenah(_brandBlue, 'Terpilih'),
              _legendaDenah(_cardBg, 'Siap Main'),
              _legendaDenah(_brandBlueSoft, 'Antre (<20m)'),
              _legendaDenah(Colors.grey.shade300, 'Terisi'),
            ],
          ),
        ],
      ),
    );
  }

  /// Satu kotak meja di dalam denah.
  Widget _buildKotakDenah(_ArenaTableItem meja) {
    final dipilih = meja.id == _selectedTableId;

    // Warna kotak ditentukan oleh status meja.
    Color warnaLatar = _cardBg; // tersedia
    Color warnaTeks = _textPrimary;
    if (dipilih) {
      warnaLatar = _brandBlue;
      warnaTeks = Colors.white;
    } else if (meja.status == StatusMeja.hampirSelesai) {
      warnaLatar = _brandBlueSoft;
    } else if (meja.status == StatusMeja.terpakai) {
      warnaLatar = Colors.grey.shade300;
      warnaTeks = _textSecondary;
    }

    return GestureDetector(
      onTap: () => _pilihMeja(meja),
      child: Container(
        width: 62,
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: warnaLatar,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: dipilih ? _brandBlue : _borderLight),
        ),
        child: Column(
          children: [
            Text(
              meja.code,
              style: TextStyle(color: warnaTeks, fontSize: 11, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 3),
            Icon(Icons.circle, size: 5, color: warnaTeks),
          ],
        ),
      ),
    );
  }

  Widget _legendaDenah(Color warna, String teks) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: warna,
            borderRadius: BorderRadius.circular(2),
            border: Border.all(color: _borderLight),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          teks,
          style: const TextStyle(color: _textSecondary, fontSize: 10.5, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }

  // ---------- Kartu meja (tampilan daftar) ----------

  /// Kotak gambar meja. Ganti dengan Image.asset(...) kalau sudah ada foto.
  Widget _buildGambarMeja(_ArenaTableItem meja, {double ukuran = 82}) {
    return Container(
      width: ukuran,
      height: ukuran,
      decoration: BoxDecoration(
        color: const Color(0xFF151C2C),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(meja.fallbackIcon, color: const Color(0xFF60A5FA), size: 26),
          const SizedBox(height: 6),
          _labelKecil(
            meja.sizeTag,
            warnaLatar: Colors.black54,
            warnaTeks: Colors.white,
            ukuran: 9.5,
          ),
        ],
      ),
    );
  }

  /// Tombol aksi di kartu meja. Teks dan fungsinya tergantung status meja.
  Widget _buildTombolMeja(_ArenaTableItem meja, bool dipilih) {
    if (dipilih) {
      return ElevatedButton.icon(
        onPressed: () => setState(() => _currentIndex = 1),
        icon: const Icon(Icons.check_circle_outline, size: 16),
        label: const Text(
          'Meja Terpilih',
          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: _brandBlue,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }

    String teks = 'Pilih Meja Ini';
    if (meja.status == StatusMeja.hampirSelesai) teks = meja.statusLabel;
    if (meja.status == StatusMeja.terpakai) teks = 'Sedang Terpakai';

    return OutlinedButton(
      onPressed: () => _pilihMeja(meja),
      style: OutlinedButton.styleFrom(
        backgroundColor: _bgPage,
        foregroundColor: _textPrimary,
        side: const BorderSide(color: _borderLight),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Text(
        teks,
        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
      ),
    );
  }

  Widget _buildTableCard(_ArenaTableItem meja) {
    final dipilih = meja.id == _selectedTableId;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: dipilih ? _brandBlue : _borderLight,
          width: dipilih ? 1.8 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Baris atas: badge dan status
          Row(
            children: [
              _labelKecil(
                meja.badgeText,
                warnaLatar: dipilih ? _brandBlue : _brandBlueSoft,
                warnaTeks: dipilih ? Colors.white : _brandBlue,
                berat: FontWeight.w800,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: _labelKecil(
                  meja.subBadgeText,
                  warnaLatar: _softSurface,
                  warnaTeks: _textSecondary,
                  berat: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Text(
                '• ${meja.statusLabel}',
                style: TextStyle(
                  color: _warnaStatus(meja.status),
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Gambar dan keterangan meja
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildGambarMeja(meja),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      meja.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: _textPrimary,
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      meja.specs,
                      style: const TextStyle(color: _textSecondary, fontSize: 11.5),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: meja.tags
                          .map(
                            (tag) => _labelKecil(
                              tag,
                              warnaLatar: _bgPage,
                              warnaTeks: _textSecondary,
                              berat: FontWeight.w600,
                            ),
                          )
                          .toList(),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: _borderLight),
          const SizedBox(height: 10),
          // Baris bawah: tarif dan tombol
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Tarif Sesi',
                    style: TextStyle(color: _textSecondary, fontSize: 11),
                  ),
                  Text(
                    '${_formatRupiah(meja.pricePerHour)} /jam',
                    style: const TextStyle(
                      color: _textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              _buildTombolMeja(meja, dipilih),
            ],
          ),
        ],
      ),
    );
  }

  // ---------- Kartu meja (tampilan grid, lebih ringkas) ----------
  Widget _buildTableGridCard(_ArenaTableItem meja) {
    final dipilih = meja.id == _selectedTableId;

    return GestureDetector(
      onTap: () => _pilihMeja(meja),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: _cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: dipilih ? _brandBlue : _borderLight,
            width: dipilih ? 1.8 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: _buildGambarMeja(meja, ukuran: 70)),
            const SizedBox(height: 8),
            Text(
              meja.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: _textPrimary,
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '• ${meja.statusLabel}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: _warnaStatus(meja.status),
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            const Spacer(),
            Text(
              '${_formatRupiah(meja.pricePerHour)} /jam',
              style: const TextStyle(
                color: _brandBlue,
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------- Kartu promo member ----------
  Widget _buildMemberPromoCard() {
    final adaMember = widget.member != null && widget.member!.isNotEmpty;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _borderLight),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: _brandBlueSoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.local_offer, color: _brandBlue, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  adaMember
                      ? 'Promo Khusus Member ${widget.member}'
                      : 'Info Promo Member',
                  style: const TextStyle(
                    color: _textPrimary,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Free Welcome Mocktail untuk sesi booking 2 jam atau lebih.',
                  style: TextStyle(color: _textSecondary, fontSize: 11.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------- Teks bantuan di bagian bawah ----------
  Widget _buildBantuanCard() {
    return const Padding(
      padding: EdgeInsets.fromLTRB(8, 24, 8, 8),
      child: Text(
        'Kendala meja? Hubungi Floor Manager via WhatsApp di outlet Senayan Arena.',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 12, color: _textSecondary),
      ),
    );
  }

  // ---------- Bar ringkasan meja terpilih (melayang di bawah) ----------
  Widget _buildRingkasanPilihan() {
    final meja = _selectedTable;
    final totalHarga = meja.pricePerHour * _durationHours;
    final jamMulai = _startTimes[_selectedSlotIndex];

    return FloatingBookingBar(
      tableCode: meja.code,
      tableName: meja.name,
      summaryText:
          'Mulai $jamMulai WIB ($_durationHours Jam) • ${_formatRupiah(totalHarga)}',
      onNext: () => setState(() => _currentIndex = 1),
    );
  }

  // ---------- Tab Home (gabungan semua bagian di atas) ----------
  Widget _buildHomeTab() {
    final daftarMeja = _filteredTables;

    // Isi daftar meja: kosong, grid, atau daftar biasa.
    Widget isiDaftarMeja;
    if (daftarMeja.isEmpty) {
      isiDaftarMeja = Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: _cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _borderLight),
        ),
        child: const Text(
          'Meja tidak ditemukan sesuai filter/pencarian.',
          textAlign: TextAlign.center,
          style: TextStyle(color: _textSecondary, fontSize: 13),
        ),
      );
    } else if (_isGridView) {
      isiDaftarMeja = GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 0.85,
        ),
        itemCount: daftarMeja.length,
        itemBuilder: (context, index) => _buildTableGridCard(daftarMeja[index]),
      );
    } else {
      isiDaftarMeja = Column(
        children: daftarMeja.map(_buildTableCard).toList(),
      );
    }

    return Stack(
      children: [
        RefreshIndicator(
          color: _brandBlue,
          backgroundColor: _cardBg,
          onRefresh: _loadInitialData,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 96),
            children: [
              _buildGreetingSection(),
              const SizedBox(height: 16),
              _buildOutletCard(),
              const SizedBox(height: 16),
              _buildScheduleSection(),
              const SizedBox(height: 14),
              _buildFilterRow(),
              const SizedBox(height: 14),
              _buildArenaMapCard(),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Daftar Meja Unggulan',
                    style: TextStyle(color: _textPrimary, fontSize: 15.5, fontWeight: FontWeight.w800),
                  ),
                  Text(
                    _isLoadingTables ? 'Memuat dari API...' : 'Diurutkan: Tersedia Sekarang',
                    style: const TextStyle(color: _textSecondary, fontSize: 11),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              isiDaftarMeja,
              const SizedBox(height: 4),
              _buildMemberPromoCard(),
              _buildBantuanCard(),
            ],
          ),
        ),
        Positioned(
          left: 12,
          right: 12,
          bottom: 8,
          child: _buildRingkasanPilihan(),
        ),
      ],
    );
  }

  // ---------- Tab sementara (Member dan Profil) ----------
  Widget _buildSimplePlaceholderTab({
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    final nama = _namaUser.isEmpty ? 'Player' : _namaUser;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 44, color: _brandBlue),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(color: _textPrimary, fontSize: 18, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Text(
              '$subtitle ($nama)',
              textAlign: TextAlign.center,
              style: const TextStyle(color: _textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => setState(() => _currentIndex = 0),
              style: ElevatedButton.styleFrom(
                backgroundColor: _brandBlue,
                foregroundColor: Colors.white,
              ),
              child: const Text('Kembali ke Home'),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // BUILD UTAMA
  // ============================================================
  @override
  Widget build(BuildContext context) {
    // Isi setiap tab di menu bawah (urutannya sama dengan menu).
    final halaman = <Widget>[
      _buildHomeTab(),
      BookingPage(notifier: _bookingNotifier),
      _buildSimplePlaceholderTab(
        title: 'Member Lounge',
        subtitle: 'Cek status member & reward aktif',
        icon: Icons.star_outline_rounded,
      ),
      HistoryPage(notifier: _bookingNotifier),
      _buildSimplePlaceholderTab(
        title: 'Profil Akun',
        subtitle: 'Informasi sesi pengguna aktif',
        icon: Icons.person_outline,
      ),
    ];

    return Scaffold(
      backgroundColor: _bgPage,
      body: SafeArea(
        // ListenableBuilder: layar ikut diperbarui saat data di notifier berubah.
        child: ListenableBuilder(
          listenable: _bookingNotifier,
          builder: (context, _) {
            return Column(
              children: [
                _buildTopHeader(),
                Expanded(
                  child: IndexedStack(index: _currentIndex, children: halaman),
                ),
              ],
            );
          },
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: _cardBg,
        selectedItemColor: _brandBlue,
        unselectedItemColor: _textSecondary,
        selectedLabelStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
        unselectedLabelStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.sports_bar_outlined),
            activeIcon: Icon(Icons.sports_bar_rounded),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.table_bar_outlined),
            activeIcon: Icon(Icons.table_bar_rounded),
            label: 'Booking',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.star_outline_rounded),
            activeIcon: Icon(Icons.star_rounded),
            label: 'Member',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long_outlined),
            activeIcon: Icon(Icons.receipt_long_rounded),
            label: 'Riwayat',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person_rounded),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}