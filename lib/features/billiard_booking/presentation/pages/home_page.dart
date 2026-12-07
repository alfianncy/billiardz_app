import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
<<<<<<< HEAD
import 'meja_images.dart';
=======
>>>>>>> 09552cd (contoh)
import 'meja_foto.dart';

// ============================================================
// HOME PAGE - Daftar & Pilih Meja (terhubung ke API dosen)
//
// File ini berdiri sendiri: hanya butuh paket "dio" dan tidak
// memakai service/entity lain, jadi tidak akan bentrok dengan
// kode lain di proyekmu.
//
// Letakkan di: lib/features/billiard_booking/presentation/pages/home_page.dart
// ============================================================

/// Tiga kondisi sebuah meja.
enum _Status { tersedia, hampirSelesai, terpakai }

/// Satu meja billiard.
class _Meja {
  final int id;
  final String kode; // contoh: VIP 01, T-02, SNK-04
  final String nama; // contoh: Meja 01 • Rasson Ox 9ft
  final String kategori; // 'VIP Room', 'Regular', atau 'Snooker'
  final String badge;
  final String tag;
  final _Status status;
  final String labelStatus;
  final String deskripsi;
  final List<String> fitur;
  final String ukuran;
  final int harga;

  const _Meja({
    required this.id,
    required this.kode,
    required this.nama,
    required this.kategori,
    required this.badge,
    required this.tag,
    required this.status,
    required this.labelStatus,
    required this.deskripsi,
    required this.fitur,
    required this.ukuran,
    required this.harga,
  });
}

class HomePage extends StatefulWidget {
  // Semua parameter bersifat opsional, supaya halaman lain yang
  // membuka HomePage (misalnya halaman login) tidak error.
  final Object? username;
  final Object? userName;
  final Object? member;
  final Object? token;
  final Object? userId;
  final Object? notifier;

  // Diisi oleh MainShell: tombol "Lanjut" membuka tab Booking,
  // dan banner promo membuka tab Member.
  final VoidCallback? onBookNow;
  final VoidCallback? onOpenMembership;

  const HomePage({
    super.key,
    this.username,
    this.userName,
    this.member,
    this.token,
    this.userId,
    this.notifier,
    this.onBookNow,
    this.onOpenMembership,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // ------------------------------------------------------------
  // KONEKSI API
  // ------------------------------------------------------------
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: 'https://apilearn.kaylabs.id/api/v1/p-10lb7nap',
      // PENTING: satuannya DETIK, bukan milidetik.
      connectTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 20),
      headers: {'Accept': 'application/json'},
    ),
  );

  // Nama resource meja di API dosen.
  static const String _endpointMeja = '/meja';

  // ------------------------------------------------------------
  // DATA & PILIHAN
  // ------------------------------------------------------------
  List<_Meja> _dataApi = [];
  bool _sedangMuat = false;
  bool _apiTersambung = false;
  String? _pesanError;

  int _hariDipilih = 0;
  int _jamDipilih = 0;
  String _kategoriDipilih = 'Semua';
  bool _tampilGrid = false;
  int? _idDipilih;
  final int _durasiJam = 2;
  String _kataKunci = '';

  late final List<String> _jamMulai;
  late final List<String> _labelJam;
  late final List<DateTime> _hari;

  static const List<String> _namaBulan = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  static const List<String> _daftarKategori = [
    'Semua',
    'VIP Room',
    'Regular',
    'Snooker',
  ];

  // ------------------------------------------------------------
  // WARNA
  // ------------------------------------------------------------
  static const Color _bgPage = Color(0xFFF6F7FC);
  static const Color _kartu = Color(0xFFFFFFFF);
  static const Color _lavender = Color(0xFFEEF0FF);
  static const Color _biru = Color(0xFF0A14E6);
  static const Color _biruMuda = Color(0xFFE7EAFA);
  static const Color _teksUtama = Color(0xFF111318);
  static const Color _teksKedua = Color(0xFF5D6475);
  static const Color _garis = Color(0xFFE3E7F2);

  // Data contoh: dipakai kalau API gagal atau resource /meja masih kosong.
  static const List<_Meja> _dataContoh = [
    _Meja(
      id: 1,
      kode: 'VIP 01',
      nama: 'Meja 01 • Rasson Ox 9ft',
      kategori: 'VIP Room',
      badge: 'VIP SUITE',
      tag: 'IoT Ready',
      status: _Status.tersedia,
      labelStatus: 'Langsung Main',
      deskripsi: 'Private Room A • Soundproof & Karaoke',
      fitur: ['Simonis 860 Blue', 'Aramith TV Pro', 'Private AC'],
      ukuran: '9ft Pro',
      harga: 85000,
    ),
    _Meja(
      id: 2,
      kode: 'T-02',
      nama: 'Meja 02 • Brunswick Gold Crown',
      kategori: 'Regular',
      badge: 'REGULER OPEN',
      tag: 'Non-Smoking',
      status: _Status.tersedia,
      labelStatus: 'Lampu Siap Nyala',
      deskripsi: 'Main Hall Center • Akses Dekat Barista',
      fitur: ['Simonis 860 Blue', 'Master Chalk', 'Scoreboard LED'],
      ukuran: '9ft Classic',
      harga: 60000,
    ),
    _Meja(
      id: 3,
      kode: 'T-03',
      nama: 'Meja 03 • Diamond Pro-America',
      kategori: 'Regular',
      badge: 'REGULER OPEN',
      tag: '',
      status: _Status.hampirSelesai,
      labelStatus: 'Antre Sesi',
      deskripsi: 'Arena Barat • Side Bench Lounger',
      fitur: ['Simonis 760', 'Aramith Premier', 'Carbon Cues Ready'],
      ukuran: '9ft Pro',
      harga: 55000,
    ),
    _Meja(
      id: 4,
      kode: 'SNK-04',
      nama: 'Meja 04 • Star Tournament 12ft',
      kategori: 'Snooker',
      badge: 'SNOOKER 12FT',
      tag: 'Heated Slate ON',
      status: _Status.tersedia,
      labelStatus: 'Tersedia',
      deskripsi: 'Khusus Snooker • Ruang Khusus Akustik',
      fitur: ['Strachan 6811', 'Steel Block Cushions', 'Extension Cues'],
      ukuran: '12ft Star',
      harga: 110000,
    ),
  ];

  // ------------------------------------------------------------
  // SIKLUS HIDUP
  // ------------------------------------------------------------
  @override
  void initState() {
    super.initState();
    _siapkanJadwal();
    _muatMeja();
  }

  /// Menyusun tanggal dan jam berdasarkan waktu sekarang.
  void _siapkanJadwal() {
    final sekarang = DateTime.now();

    _hari = [
      sekarang,
      sekarang.add(const Duration(days: 1)),
      sekarang.add(const Duration(days: 2)),
    ];

    final jamBerikut1 = (sekarang.hour + 1) % 24;
    final jamBerikut2 = (sekarang.hour + 2) % 24;
    final jamSekarang = '${_dua(sekarang.hour)}:${_dua(sekarang.minute)}';

    _jamMulai = [
      jamSekarang,
      '${_dua(jamBerikut1)}:00',
      '${_dua(jamBerikut2)}:00',
    ];
    _labelJam = [
      'Main Sekarang ($jamSekarang)',
      '${_dua(jamBerikut1)}:00 WIB',
      '${_dua(jamBerikut2)}:00 WIB',
    ];
  }

  String _dua(int angka) => angka.toString().padLeft(2, '0');

  // ------------------------------------------------------------
  // AMBIL DATA MEJA DARI API
  // ------------------------------------------------------------
  Future<void> _muatMeja() async {
    setState(() {
      _sedangMuat = true;
      _pesanError = null;
    });

    try {
      final respon = await _dio.get(_endpointMeja);
      final data = respon.data;

      // API bisa mengirim daftar langsung, atau dibungkus {"data": [...]}.
      List<dynamic> daftar = [];
      if (data is List) {
        daftar = data;
      } else if (data is Map) {
        final isi = data['data'] ?? data['meja'] ?? data['items'];
        if (isi is List) {
          daftar = isi;
        }
      }

      final hasil = <_Meja>[];
      for (int i = 0; i < daftar.length; i++) {
        final item = daftar[i];
        if (item is Map) {
          hasil.add(_ubahJadiMeja(Map<String, dynamic>.from(item), i + 1));
        }
      }

      if (!mounted) return;
      setState(() {
        _dataApi = hasil;
        _apiTersambung = true;
        _pilihMejaAwalKalauPerlu();
      });
    } on DioException catch (e) {
      if (!mounted) return;
      setState(() {
        _apiTersambung = false;
        _pesanError = _jelaskanError(e);
        _pilihMejaAwalKalauPerlu();
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _apiTersambung = false;
        _pesanError = 'Terjadi kesalahan: $e';
        _pilihMejaAwalKalauPerlu();
      });
    } finally {
      if (mounted) {
        setState(() => _sedangMuat = false);
      }
    }
  }

  /// Kalau belum ada meja terpilih (atau meja terpilih sudah tidak ada),
  /// pilih meja pertama yang tersedia.
  void _pilihMejaAwalKalauPerlu() {
    final semua = _semuaMeja;
    if (semua.isEmpty) return;

    final masihAda = semua.any((m) => m.id == _idDipilih);
    if (masihAda) return;

    for (final meja in semua) {
      if (meja.status == _Status.tersedia) {
        _idDipilih = meja.id;
        return;
      }
    }
    _idDipilih = semua.first.id;
  }

  String _jelaskanError(DioException e) {
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      return 'koneksi terlalu lambat';
    }
    if (e.type == DioExceptionType.connectionError) {
      return 'tidak bisa tersambung (jika di Chrome, kemungkinan diblokir CORS)';
    }
    final kode = e.response?.statusCode;
    if (kode == 404) return 'resource $_endpointMeja tidak ditemukan (404)';
    if (kode != null) return 'server menjawab kode $kode';
    return e.message ?? 'kesalahan tidak diketahui';
  }

  // ------------------------------------------------------------
  // MENGUBAH DATA API MENJADI _Meja
  // ------------------------------------------------------------

  /// Mengambil nilai pertama yang ada dari beberapa kemungkinan nama field.
  dynamic _ambil(Map<String, dynamic> data, List<String> daftarKunci) {
    for (final kunci in daftarKunci) {
      final nilai = data[kunci];
      if (nilai != null && nilai.toString().trim().isNotEmpty) {
        return nilai;
      }
    }
    return null;
  }

  String _teks(
    Map<String, dynamic> data,
    List<String> daftarKunci,
    String bawaan,
  ) {
    final nilai = _ambil(data, daftarKunci);
    return nilai == null ? bawaan : nilai.toString().trim();
  }

  int _angka(Map<String, dynamic> data, List<String> daftarKunci, int bawaan) {
    final nilai = _ambil(data, daftarKunci);
    if (nilai == null) return bawaan;
    if (nilai is num) return nilai.toInt();

    final teks = nilai.toString().trim();
    final desimal = double.tryParse(teks);
    if (desimal != null) return desimal.toInt();

    // Buang huruf dan simbol, contoh: "Rp 60.000" menjadi 60000.
    final hanyaAngka = teks.replaceAll(RegExp(r'[^0-9]'), '');
    return int.tryParse(hanyaAngka) ?? bawaan;
  }

  _Status _tentukanStatus(String teks) {
    final s = teks.toLowerCase();
    if (s.contains('terpakai') ||
        s.contains('dipakai') ||
        s.contains('penuh') ||
        s.contains('booked') ||
        s.contains('occupied')) {
      return _Status.terpakai;
    }
    if (s.contains('antre') || s.contains('hampir') || s.contains('soon')) {
      return _Status.hampirSelesai;
    }
    return _Status.tersedia;
  }

  _Meja _ubahJadiMeja(Map<String, dynamic> data, int urutan) {
    final id = _angka(data, ['id', 'meja_id', 'id_meja'], urutan);

    final namaMentah = _teks(data, [
      'nama_meja',
      'nama',
      'name',
      'nomor_meja',
      'no_meja',
    ], 'Meja ${_dua(urutan)}');
    final kategoriMentah = _teks(data, [
      'tipe_meja',
      'kategori',
      'tipe',
      'jenis',
      'type',
      'category',
    ], 'Regular').toLowerCase();
    final statusMentah = _teks(data, ['status', 'kondisi'], 'tersedia');

    final adalahVip = kategoriMentah.contains('vip');
    final adalahSnooker = kategoriMentah.contains('snooker');

    // Nomor meja: ambil angka dari nama, kalau tidak ada pakai id.
    final angkaDiNama = RegExp(r'\d+').firstMatch(namaMentah)?.group(0);
    final nomor = _dua(int.tryParse(angkaDiNama ?? '') ?? id);

    // Nama yang ditampilkan.
    final hanyaAngka = RegExp(r'^\d+$').hasMatch(namaMentah);
    String nama;
    if (hanyaAngka) {
      nama = 'Meja $nomor';
    } else if (namaMentah.toLowerCase().contains('meja')) {
      nama = namaMentah;
    } else {
      nama = 'Meja $nomor • $namaMentah';
    }

    final status = _tentukanStatus(statusMentah);
    String labelStatus = 'Langsung Main';
    if (status == _Status.hampirSelesai) labelStatus = 'Antre Sesi';
    if (status == _Status.terpakai) labelStatus = 'Terpakai';

    // Nilai bawaan berdasarkan jenis meja.
    String kategori = 'Regular';
    String kode = 'T-$nomor';
    String badge = 'REGULER OPEN';
    String tag = 'Non-Smoking';
    String ukuran = '9ft Classic';
    String deskripsiBawaan = 'Main Hall • Akses Dekat Barista';
    List<String> fitur = ['Simonis 860 Blue', 'Master Chalk', 'Scoreboard LED'];
    int hargaBawaan = 60000;

    if (adalahVip) {
      kategori = 'VIP Room';
      kode = 'VIP $nomor';
      badge = 'VIP SUITE';
      tag = 'IoT Ready';
      ukuran = '9ft Pro';
      deskripsiBawaan = 'Private Room • Soundproof & Karaoke';
      fitur = ['Simonis 860 Blue', 'Aramith TV Pro', 'Private AC'];
      hargaBawaan = 85000;
    } else if (adalahSnooker) {
      kategori = 'Snooker';
      kode = 'SNK-$nomor';
      badge = 'SNOOKER 12FT';
      tag = 'Heated Slate ON';
      ukuran = '12ft Star';
      deskripsiBawaan = 'Khusus Snooker • Ruang Khusus Akustik';
      fitur = ['Strachan 6811', 'Steel Block Cushions', 'Extension Cues'];
      hargaBawaan = 110000;
    }

    return _Meja(
      id: id,
      kode: kode,
      nama: nama,
      kategori: kategori,
      badge: badge,
      tag: tag,
      status: status,
      labelStatus: labelStatus,
      deskripsi: _teks(data, [
        'deskripsi',
        'keterangan',
        'description',
      ], deskripsiBawaan),
      fitur: fitur,
      ukuran: ukuran,
      harga: _angka(data, [
        'harga_per_jam',
        'tarif_per_jam',
        'tarif',
        'harga',
        'price',
      ], hargaBawaan),
    );
  }

  // ------------------------------------------------------------
  // DATA YANG DIPAKAI LAYAR
  // ------------------------------------------------------------

  /// Data dari API kalau ada isinya, kalau tidak pakai data contoh.
  List<_Meja> get _semuaMeja => _dataApi.isNotEmpty ? _dataApi : _dataContoh;

  bool get _pakaiDataContoh => _dataApi.isEmpty;

  _Meja get _mejaTerpilih {
    final semua = _semuaMeja;
    for (final meja in semua) {
      if (meja.id == _idDipilih) return meja;
    }
    return semua.first;
  }

  /// Meja setelah disaring kategori dan kolom pencarian.
  List<_Meja> get _mejaTampil {
    final kunci = _kataKunci.trim().toLowerCase();

    return _semuaMeja.where((meja) {
      final cocokKategori =
          _kategoriDipilih == 'Semua' || meja.kategori == _kategoriDipilih;
      final cocokCari =
          kunci.isEmpty ||
          meja.nama.toLowerCase().contains(kunci) ||
          meja.kode.toLowerCase().contains(kunci) ||
          meja.kategori.toLowerCase().contains(kunci);
      return cocokKategori && cocokCari;
    }).toList();
  }

  // ------------------------------------------------------------
  // FUNGSI BANTU
  // ------------------------------------------------------------
  String _rupiah(int jumlah) {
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

  void _tampilkanPesan(String pesan) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(pesan), behavior: SnackBarBehavior.floating),
    );
  }

  void _pilihMeja(_Meja meja) {
    if (meja.status == _Status.terpakai) {
      _tampilkanPesan('${meja.nama} sedang terpakai');
      return;
    }
    setState(() => _idDipilih = meja.id);
  }

  /// Tombol "Lanjut": buka tab Booking (diatur oleh MainShell).
  void _lanjutBooking() {
    final aksi = widget.onBookNow;
    if (aksi != null) {
      aksi();
    } else {
      _tampilkanPesan('Buka tab Booking untuk melanjutkan');
    }
  }

  /// Banner promo: buka tab Member (diatur oleh MainShell).
  void _bukaMembership() {
    final aksi = widget.onOpenMembership;
    if (aksi != null) {
      aksi();
    }
  }

  Color _warnaStatus(_Status status) {
    return status == _Status.tersedia ? _biru : _teksKedua;
  }

  // ============================================================
  // TAMPILAN
  // ============================================================
  @override
  Widget build(BuildContext context) {
    // Halaman ini hanya "isi" tab Home. Header atas dan menu bawah
    // sudah disediakan oleh MainShell, jadi tidak dibuat lagi di sini.
    return Container(
      color: _bgPage,
      child: Column(
        children: [
          Expanded(
            child: RefreshIndicator(
              color: _biru,
              onRefresh: _muatMeja,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                children: [
                  _buildKartuOutlet(),
                  const SizedBox(height: 20),
                  _buildJadwal(),
                  const SizedBox(height: 16),
                  _buildBarisKategori(),
                  const SizedBox(height: 16),
                  _buildKartuDenah(),
                  const SizedBox(height: 20),
                  _buildJudulDaftar(),
                  const SizedBox(height: 8),
                  _buildInfoApi(),
                  const SizedBox(height: 10),
                  _buildIsiDaftar(),
                  const SizedBox(height: 4),
                  GestureDetector(
                    onTap: _bukaMembership,
                    child: _buildBannerPromo(),
                  ),
                ],
              ),
            ),
          ),
          _buildBarRingkasan(),
        ],
      ),
    );
  }

  // ---------- Kartu outlet ----------
  Widget _buildKartuOutlet() {
    final semua = _semuaMeja;
    final total = semua.length;
    final tersedia = semua.where((m) => m.status == _Status.tersedia).length;
    final hampir = semua.where((m) => m.status == _Status.hampirSelesai).length;
    final terpakai = semua.where((m) => m.status == _Status.terpakai).length;

    // Persentase meja yang siap main (0.0 sampai 1.0).
    final rasio = total == 0 ? 0.0 : tersedia / total;
    final persen = (rasio * 100).round();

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
                  Icon(Icons.storefront_outlined, size: 14, color: _biru),
                  SizedBox(width: 6),
                  Text(
                    'OUTLET AKTIF',
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      color: _biru,
                    ),
                  ),
                ],
              ),
              GestureDetector(
                onTap: _muatMeja,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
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
                          color: _teksUtama,
                        ),
                      ),
                      Icon(
                        Icons.keyboard_arrow_down,
                        size: 14,
                        color: _teksUtama,
                      ),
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
              color: _teksUtama,
            ),
          ),
          const SizedBox(height: 2),
          const Text(
            'Fairground SCBD Lot 14, Gelora, Jakarta Pusat',
            style: TextStyle(fontSize: 11, color: _teksKedua),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Row(
                  children: [
                    const Icon(Icons.circle, size: 8, color: _biru),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        '$tersedia dari $total Meja Kosong',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: _teksUtama,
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
                  color: _biru.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '$persen% Siap Main',
                  style: const TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: _biru,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: rasio.clamp(0.0, 1.0).toDouble(),
              minHeight: 6,
              backgroundColor: Colors.grey.shade300,
              valueColor: const AlwaysStoppedAnimation<Color>(_biru),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 12,
            runSpacing: 4,
            children: [
              _legendaBulat(_biru, '$tersedia Tersedia'),
              _legendaBulat(
                _biru.withValues(alpha: 0.35),
                '$hampir Hampir Selesai',
              ),
              _legendaBulat(Colors.grey.shade400, '$terpakai Terpakai'),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            onChanged: (nilai) => setState(() => _kataKunci = nilai),
            style: const TextStyle(color: _teksUtama, fontSize: 12),
            cursorColor: _biru,
            decoration: InputDecoration(
              hintText: 'Cari meja (cth. Meja 01, VIP, Snooker)',
              hintStyle: const TextStyle(fontSize: 12, color: _teksKedua),
              prefixIcon: const Icon(Icons.search, size: 20, color: _teksUtama),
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

  Widget _legendaBulat(Color warna, String teks) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.circle, size: 7, color: warna),
        const SizedBox(width: 4),
        Text(teks, style: const TextStyle(fontSize: 10, color: _teksKedua)),
      ],
    );
  }

  // ---------- Jadwal sesi main ----------
  Widget _buildJadwal() {
    final semua = _semuaMeja;
    final tersedia = semua.where((m) => m.status == _Status.tersedia).length;
    const labelHari = ['HARI INI', 'BESOK', 'LUSA'];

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
                color: _teksUtama,
              ),
            ),
            Text(
              'WIB (Jakarta)',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: _biru,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 84,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: labelHari.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final dipilih = _hariDipilih == index;
              final tanggal = _hari[index];
              final teksTanggal =
                  '${tanggal.day} ${_namaBulan[tanggal.month - 1]}';
              // Hari ini: jumlah meja tersedia. Hari lain: semua meja.
              final jumlah = index == 0 ? tersedia : semua.length;

              return GestureDetector(
                onTap: () => setState(() => _hariDipilih = index),
                child: Container(
                  width: 108,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: dipilih ? _biru : _lavender,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        labelHari[index],
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          color: dipilih ? Colors.white70 : _teksKedua,
                        ),
                      ),
                      Text(
                        teksTanggal,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: dipilih ? Colors.white : _teksUtama,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: dipilih
                              ? Colors.white.withValues(alpha: 0.2)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '$jumlah Meja',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            color: dipilih ? Colors.white : _teksKedua,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 40,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _labelJam.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) => _buildPil(
              label: _labelJam[index],
              dipilih: _jamDipilih == index,
              ikon: index == 0 ? Icons.bolt : null,
              onTap: () => setState(() => _jamDipilih = index),
            ),
          ),
        ),
      ],
    );
  }

  /// Tombol bulat kecil (dipakai untuk pilihan jam dan kategori).
  Widget _buildPil({
    required String label,
    required bool dipilih,
    required VoidCallback onTap,
    IconData? ikon,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: dipilih ? _biru : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: dipilih ? _biru : _garis),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (ikon != null) ...[
              Icon(ikon, size: 14, color: dipilih ? Colors.white : _biru),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: dipilih ? Colors.white : _teksUtama,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------- Filter kategori ----------
  Widget _buildBarisKategori() {
    final semua = _semuaMeja;

    String labelKategori(String kategori) {
      if (kategori == 'Semua') return 'Semua (${semua.length})';
      final jumlah = semua.where((m) => m.kategori == kategori).length;
      return '$kategori ($jumlah)';
    }

    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 38,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _daftarKategori.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final kategori = _daftarKategori[index];
                return _buildPil(
                  label: labelKategori(kategori),
                  dipilih: _kategoriDipilih == kategori,
                  onTap: () => setState(() => _kategoriDipilih = kategori),
                );
              },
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
              _tombolTampilan(
                Icons.view_agenda_outlined,
                !_tampilGrid,
                () => setState(() => _tampilGrid = false),
              ),
              _tombolTampilan(
                Icons.grid_view,
                _tampilGrid,
                () => setState(() => _tampilGrid = true),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _tombolTampilan(IconData ikon, bool aktif, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: aktif ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(ikon, size: 16, color: aktif ? _biru : _teksKedua),
      ),
    );
  }

  // ---------- Denah arena ----------
  Widget _buildKartuDenah() {
    final semua = _semuaMeja;
    final mejaVip = semua.where((m) => m.kategori == 'VIP Room').toList();
    final mejaLain = semua.where((m) => m.kategori != 'VIP Room').toList();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _garis),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.map_outlined, size: 16, color: _biru),
                  SizedBox(width: 6),
                  Text(
                    'Denah Arena Mini (Live)',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: _teksUtama,
                    ),
                  ),
                ],
              ),
              Text(
                'TAP MEJA',
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                  color: _biru,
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
                  style: TextStyle(fontSize: 10, color: _teksKedua),
                ),
                const SizedBox(height: 6),
                if (mejaVip.isEmpty)
                  const Text(
                    'Belum ada meja VIP',
                    style: TextStyle(fontSize: 10, color: _teksKedua),
                  )
                else
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: mejaVip.map(_buildKotakDenah).toList(),
                  ),
                const SizedBox(height: 10),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Main Open Hall & Snooker',
                      style: TextStyle(fontSize: 10, color: _teksKedua),
                    ),
                    Text(
                      'Pendant Lamp On',
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        color: _biru,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                if (mejaLain.isEmpty)
                  const Text(
                    'Belum ada meja',
                    style: TextStyle(fontSize: 10, color: _teksKedua),
                  )
                else
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: mejaLain.map(_buildKotakDenah).toList(),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 12,
            runSpacing: 4,
            children: [
              _legendaKotak(_biru, 'Terpilih'),
              _legendaKotak(_biru.withValues(alpha: 0.15), 'Siap Main'),
              _legendaKotak(const Color(0xFFE0E2F0), 'Antre (<20m)'),
              _legendaKotak(Colors.grey.shade300, 'Terisi'),
            ],
          ),
        ],
      ),
    );
  }

  /// Satu kotak meja di dalam denah.
  Widget _buildKotakDenah(_Meja meja) {
    final dipilih = meja.id == _idDipilih;

    // Warna kotak ditentukan oleh status meja.
    Color warnaLatar = _biru.withValues(alpha: 0.12); // tersedia
    Color warnaTeks = _biru;
    if (dipilih) {
      warnaLatar = _biru;
      warnaTeks = Colors.white;
    } else if (meja.status == _Status.hampirSelesai) {
      warnaLatar = const Color(0xFFE0E2F0);
      warnaTeks = _teksKedua;
    } else if (meja.status == _Status.terpakai) {
      warnaLatar = Colors.grey.shade300;
      warnaTeks = Colors.grey.shade600;
    }

    return GestureDetector(
      onTap: () => _pilihMeja(meja),
      child: Container(
        width: 62,
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: warnaLatar,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Text(
              meja.kode,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: warnaTeks,
              ),
            ),
            const SizedBox(height: 3),
            Icon(Icons.circle, size: 5, color: warnaTeks),
          ],
        ),
      ),
    );
  }

  Widget _legendaKotak(Color warna, String teks) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(
            color: warna,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 4),
        Text(teks, style: const TextStyle(fontSize: 10, color: _teksKedua)),
      ],
    );
  }

  // ---------- Daftar meja ----------
  Widget _buildJudulDaftar() {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          'Daftar Meja Unggulan',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: _teksUtama,
          ),
        ),
        Text(
          'Diurutkan: Tersedia Sekarang',
          style: TextStyle(fontSize: 10, color: _teksKedua),
        ),
      ],
    );
  }

  /// Keterangan status koneksi API (supaya jelas data asli atau contoh).
  Widget _buildInfoApi() {
    String teks;
    Color warna;
    IconData ikon;

    if (_sedangMuat) {
      teks = 'Memuat data meja dari API...';
      warna = _teksKedua;
      ikon = Icons.sync;
    } else if (_pesanError != null) {
      teks =
          'Gagal memuat dari API: $_pesanError. Menampilkan data contoh. Tarik layar ke bawah untuk mencoba lagi.';
      warna = const Color(0xFFDC2626);
      ikon = Icons.error_outline;
    } else if (_apiTersambung && _pakaiDataContoh) {
      teks =
          'API tersambung, tapi resource $_endpointMeja masih kosong. Menampilkan data contoh.';
      warna = const Color(0xFFB45309);
      ikon = Icons.info_outline;
    } else if (_apiTersambung) {
      teks = 'Terhubung ke API • ${_dataApi.length} meja dimuat';
      warna = const Color(0xFF16A34A);
      ikon = Icons.check_circle_outline;
    } else {
      return const SizedBox.shrink();
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(ikon, size: 14, color: warna),
        const SizedBox(width: 6),
        Expanded(
          child: Text(teks, style: TextStyle(fontSize: 10.5, color: warna)),
        ),
      ],
    );
  }

  Widget _buildIsiDaftar() {
    final daftar = _mejaTampil;

    if (_sedangMuat && _dataApi.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(child: CircularProgressIndicator(color: _biru)),
      );
    }

    if (daftar.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _garis),
        ),
        child: const Text(
          'Meja tidak ditemukan sesuai filter atau pencarian.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, color: _teksKedua),
        ),
      );
    }

    if (_tampilGrid) {
      final lebar = (MediaQuery.of(context).size.width - 32 - 10) / 2;
      return Wrap(
        spacing: 10,
        runSpacing: 10,
        children: daftar.map((m) => _buildKartuGrid(m, lebar)).toList(),
      );
    }

    return Column(children: daftar.map(_buildKartuMeja).toList());
  }

  /// Label kecil berwarna.
  Widget _labelKecil(String teks, Color latar, Color warnaTeks) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: latar,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        teks,
        style: TextStyle(
          fontSize: 8.5,
          fontWeight: FontWeight.bold,
          color: warnaTeks,
        ),
      ),
    );
  }

  /// Pilih foto berdasarkan kategori meja.
  String _pathFoto(_Meja meja) {
    if (meja.kategori == 'VIP Room') return 'assets/images/meja_vip.png';
    if (meja.kategori == 'Snooker') return 'assets/images/meja_snooker.png';

    const fotoRegular = [
      'assets/images/meja_reguler.png',
      'assets/images/meja_brick.jpg',
      'assets/images/meja_maroon.jpg',
      'assets/images/meja_lounge.png',
      'assets/images/meja_dark_lounge.jpg',
      'assets/images/meja_bar_pinball.jpg',
    ];
    return fotoRegular[meja.id.abs() % fotoRegular.length];
  }

  /// Kotak gambar meja dengan foto asli.
  Widget _buildGambarMeja(_Meja meja, {double? lebar, required double tinggi}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: lebar,
        height: tinggi,
        child: Stack(
          fit: StackFit.expand,
          children: [
            fotoMejaKartu(meja.kategori, id: meja.id),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 3),
                color: Colors.black54,
                child: Text(
                  meja.ukuran,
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
      ),
    );
  }

  Widget _buildLabelStatus(_Meja meja) {
    final warna = _warnaStatus(meja.status);
    final ikon = meja.status == _Status.hampirSelesai
        ? Icons.timer_outlined
        : Icons.circle;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(ikon, size: ikon == Icons.circle ? 7.0 : 11.0, color: warna),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            meja.labelStatus,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.bold,
              color: warna,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTombolMeja(_Meja meja, bool dipilih, {bool penuh = false}) {
    String label = 'Pilih Meja Ini';
    IconData? ikon;
    if (dipilih) {
      label = 'Meja Terpilih';
      ikon = Icons.check_circle_outline;
    } else if (meja.status == _Status.hampirSelesai) {
      label = 'Antre Sesi';
      ikon = Icons.schedule;
    } else if (meja.status == _Status.terpakai) {
      label = 'Sedang Terpakai';
    }

    final tombol = SizedBox(
      height: 36,
      child: ElevatedButton(
        onPressed: () => _pilihMeja(meja),
        style: ElevatedButton.styleFrom(
          backgroundColor: dipilih ? _biru : Colors.white,
          foregroundColor: dipilih ? Colors.white : _teksUtama,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: BorderSide(color: dipilih ? _biru : _garis),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (ikon != null) ...[
              Icon(ikon, size: 14),
              const SizedBox(width: 4),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );

    return penuh ? SizedBox(width: double.infinity, child: tombol) : tombol;
  }

  Widget _buildKartuMeja(_Meja meja) {
    final dipilih = meja.id == _idDipilih;
    final adalahVip = meja.kategori == 'VIP Room';

    return GestureDetector(
      onTap: () => _pilihMeja(meja),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: dipilih ? _biru : _garis,
            width: dipilih ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Baris atas: badge, tag, dan status
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      _labelKecil(
                        meja.badge,
                        adalahVip ? _biru : _lavender,
                        adalahVip ? Colors.white : _biru,
                      ),
                      if (meja.tag.isNotEmpty)
                        Text(
                          meja.tag,
                          style: const TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            color: _teksKedua,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(child: _buildLabelStatus(meja)),
              ],
            ),
            const SizedBox(height: 10),
            // Gambar dan keterangan
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildGambarMeja(meja, lebar: 80, tinggi: 80),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        meja.nama,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: _teksUtama,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        meja.deskripsi,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 10, color: _teksKedua),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 4,
                        runSpacing: 4,
                        children: meja.fitur
                            .map((f) => _labelKecil(f, _lavender, _teksKedua))
                            .toList(),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            // Baris bawah: tarif dan tombol
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F6FB),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Tarif Sesi',
                          style: TextStyle(fontSize: 9, color: _teksKedua),
                        ),
                        Text(
                          '${_rupiah(meja.harga)} /jam',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: _biru,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  _buildTombolMeja(meja, dipilih),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Kartu ringkas untuk tampilan grid.
  Widget _buildKartuGrid(_Meja meja, double lebar) {
    final dipilih = meja.id == _idDipilih;

    return GestureDetector(
      onTap: () => _pilihMeja(meja),
      child: Container(
        width: lebar,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: dipilih ? _biru : _garis,
            width: dipilih ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildGambarMeja(meja, lebar: double.infinity, tinggi: 90),
            const SizedBox(height: 8),
            Text(
              meja.nama,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: _teksUtama,
              ),
            ),
            const SizedBox(height: 4),
            _buildLabelStatus(meja),
            const SizedBox(height: 6),
            Text(
              '${_rupiah(meja.harga)} /jam',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: _biru,
              ),
            ),
            const SizedBox(height: 8),
            _buildTombolMeja(meja, dipilih, penuh: true),
          ],
        ),
      ),
    );
  }

  // ---------- Banner promo ----------
  Widget _buildBannerPromo() {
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
            child: const Icon(Icons.local_bar_outlined, size: 20, color: _biru),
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
                    color: _teksUtama,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Sesi booking 2+ jam dapat free snack lounge',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 10, color: _teksKedua),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, size: 18, color: _teksKedua),
        ],
      ),
    );
  }

  // ---------- Bar ringkasan meja terpilih ----------
  Widget _buildBarRingkasan() {
    final meja = _mejaTerpilih;
    final total = meja.harga * _durasiJam;
    final jamMulai = _jamMulai[_jamDipilih];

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
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: _biru,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        meja.kode,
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
                        meja.nama,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: _teksUtama,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  'Mulai $jamMulai WIB ($_durasiJam Jam) • ${_rupiah(total)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: _teksKedua,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          ElevatedButton(
            onPressed: _lanjutBooking,
            style: ElevatedButton.styleFrom(
              backgroundColor: _biru,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Lanjut',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
                SizedBox(width: 6),
                Icon(Icons.arrow_forward, size: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
