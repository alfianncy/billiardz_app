import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../../application/services/auth_session.dart';
import 'payment_success_page.dart';

// ============================================================
// BOOKING PAGE - Pilih meja, durasi, jam, lalu booking ke API
// Setelah "Lanjut Bayar": reservasi -> pembayaran -> riwayat
// -> halaman Pembayaran Berhasil.
// Header atas dan menu bawah disediakan oleh MainShell.
// ============================================================

/// Satu meja billiard.
class _Meja {
  final int id;
  final String kode;
  final String nama;
  final String kategori;
  final String badge;
  final bool terpakai;
  final String statusTeks;
  final String deskripsi;
  final int harga;
  final List<String> fitur;
  final String ruang;

  const _Meja({
    required this.id,
    required this.kode,
    required this.nama,
    required this.kategori,
    required this.badge,
    required this.terpakai,
    required this.statusTeks,
    required this.deskripsi,
    required this.harga,
    required this.fitur,
    required this.ruang,
  });
}

class BookingPage extends StatefulWidget {
  final int? initialTableId;
  final int? initialDurationHours;
  final String? initialTimeSlot;
  final VoidCallback? onBookingSuccess;
  final Object? userId;
  final Object? notifier;

  const BookingPage({
    super.key,
    this.initialTableId,
    this.initialDurationHours,
    this.initialTimeSlot,
    this.onBookingSuccess,
    this.userId,
    this.notifier,
  });

  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  // ------------------------------------------------------------
  // KONEKSI API
  // ------------------------------------------------------------
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: 'https://apilearn.kaylabs.id/api/v1/p-10lb7nap',
      connectTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 20),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ),
  );

  static const String _endpointMeja = '/meja';
  static const String _endpointReservasi = '/reservasi';
  static const String _endpointPembayaran = '/pembayaran';
  static const String _endpointRiwayat = '/riwayat';

  // ------------------------------------------------------------
  // DATA & PILIHAN
  // ------------------------------------------------------------
  List<_Meja> _dataApi = [];
  bool _sedangMuat = false;
  bool _apiTersambung = false;
  bool _sedangKirim = false;
  bool _sedangIsiData = false;
  String? _pesanError;

  int _hariIndex = 0;
  String _kategoriDipilih = 'Semua';
  int? _idDipilih;
  int _durasiJam = 2;
  String _jamMulai = '19:00';
  bool _tambahStik = true;
  bool _tambahSnack = false;

  late final List<DateTime> _daftarHari;

  static const List<String> _namaHariPendek = [
    'Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min',
  ];
  static const List<String> _namaBulanPenuh = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
  ];
  static const List<String> _daftarJam = [
    '17:00', '18:00', '19:00', '20:00', '21:00', '22:00', '23:00', '00:00',
  ];
  static const List<String> _daftarKategori = [
    'Semua', 'VIP Room', 'Regular 9ft', 'Snooker 12ft',
  ];

  static const int _hargaStik = 15000;
  static const int _hargaSnack = 20000;

  // ------------------------------------------------------------
  // WARNA
  // ------------------------------------------------------------
  static const Color _bgPage = Color(0xFFF6F7FC);
  static const Color _kartu = Color(0xFFFFFFFF);
  static const Color _lembut = Color(0xFFF0F2FA);
  static const Color _biru = Color(0xFF0A14E6);
  static const Color _biruMuda = Color(0xFFE7EAFA);
  static const Color _teksUtama = Color(0xFF111318);
  static const Color _teksKedua = Color(0xFF5D6475);
  static const Color _garis = Color(0xFFE3E7F2);
  static const Color _hijauFelt = Color(0xFF063B1E);

  static const List<_Meja> _dataContoh = [
    _Meja(
      id: 1,
      kode: 'VIP 01',
      nama: 'Meja 01 • Rasson Ox 9ft',
      kategori: 'VIP Room',
      badge: 'VIP ROOM A',
      terpakai: false,
      statusTeks: 'Tersedia',
      deskripsi: 'Ruang privat ber-AC dengan sofa mewah & karaoke system',
      harga: 85000,
      fitur: ['Cloth Simonis 860 Blue', 'Aramith Pro Balls', 'Private Restroom'],
      ruang: 'VIP Room A',
    ),
    _Meja(
      id: 2,
      kode: 'T-02',
      nama: 'Meja 02 • Diamond Pro-Am 9ft',
      kategori: 'Regular 9ft',
      badge: 'REGULAR OPEN',
      terpakai: false,
      statusTeks: 'Tersedia',
      deskripsi: 'Area tengah aula utama, pencahayaan turnamen tanpa bayangan',
      harga: 55000,
      fitur: ['LED Tournament Lamp', 'Master Chalk Included', '9 Feet Standard'],
      ruang: 'Regular Hall',
    ),
    _Meja(
      id: 3,
      kode: 'T-03',
      nama: 'Meja 03 • Min Table 9ft',
      kategori: 'Regular 9ft',
      badge: 'REGULAR OPEN',
      terpakai: true,
      statusTeks: 'Sedang Digunakan',
      deskripsi: 'Sesi aktif berlangsung. Pilih jam setelah 20:30 WIB',
      harga: 50000,
      fitur: ['9 Feet Standard', 'Scoreboard LED'],
      ruang: 'Regular Hall',
    ),
    _Meja(
      id: 4,
      kode: 'SNK-04',
      nama: 'Meja 04 • Star Snooker 12ft',
      kategori: 'Snooker 12ft',
      badge: 'TOURNAMENT SNOOKER',
      terpakai: false,
      statusTeks: 'Tersedia',
      deskripsi: 'Standar resmi World Snooker Championship dengan heated slate',
      harga: 110000,
      fitur: ['Strachan 6811 Cloth', 'Steel Block Cushions', 'Precision Laser Level'],
      ruang: 'Snooker Zone',
    ),
  ];

  // ------------------------------------------------------------
  // SIKLUS HIDUP
  // ------------------------------------------------------------
  @override
  void initState() {
    super.initState();

    final sekarang = DateTime.now();
    _daftarHari = List.generate(
      7,
      (i) => sekarang.add(Duration(days: i)),
    );

    final durasiAwal = widget.initialDurationHours ?? 2;
    _durasiJam = (durasiAwal >= 1 && durasiAwal <= 4) ? durasiAwal : 2;
    _idDipilih = widget.initialTableId;

    final slotAwal = widget.initialTimeSlot;
    if (slotAwal != null && slotAwal.isNotEmpty) {
      final bersih = slotAwal.split(' ').first.trim();
      if (_daftarJam.contains(bersih) && !_jamSudahLewat(bersih)) {
        _jamMulai = bersih;
      } else {
        _pilihJamPertama();
      }
    } else {
      _pilihJamPertama();
    }

    _muatMeja();
  }

  // ------------------------------------------------------------
  // JADWAL
  // ------------------------------------------------------------
  String _dua(int angka) => angka.toString().padLeft(2, '0');

  bool _jamSudahLewat(String jam) {
    if (_hariIndex != 0) return false;
    final jamAngka = int.tryParse(jam.split(':').first) ?? 0;
    final jamBandingan = jamAngka == 0 ? 24 : jamAngka;
    return jamBandingan <= DateTime.now().hour;
  }

  void _pilihJamPertama() {
    for (final jam in _daftarJam) {
      if (!_jamSudahLewat(jam)) {
        _jamMulai = jam;
        return;
      }
    }
    _jamMulai = _daftarJam.last;
  }

  String _labelHari(DateTime tanggal, int index) {
    if (index == 0) return 'HARI INI';
    if (index == 1) return 'BESOK';
    if (tanggal.weekday == DateTime.friday || tanggal.weekday == DateTime.saturday) {
      return 'WEEKEND';
    }
    if (tanggal.weekday == DateTime.sunday) return 'MINGGU';
    return _namaHariPendek[tanggal.weekday - 1].toUpperCase();
  }

  String _jamSelesai() {
    final bagian = _jamMulai.split(':');
    final jamAwal = int.tryParse(bagian.first) ?? 19;
    final menit = bagian.length > 1 ? bagian[1] : '00';
    final jamAkhir = (jamAwal + _durasiJam) % 24;
    return '${_dua(jamAkhir)}:$menit';
  }

  String _tanggalMain() {
    var tanggal = _daftarHari[_hariIndex];
    if (_jamMulai == '00:00') {
      tanggal = tanggal.add(const Duration(days: 1));
    }
    return '${tanggal.year}-${_dua(tanggal.month)}-${_dua(tanggal.day)}';
  }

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

  void _pilihMejaAwalKalauPerlu() {
    final semua = _semuaMeja;
    if (semua.isEmpty) return;

    final dipilihMasihAda = semua.any((m) => m.id == _idDipilih && !m.terpakai);
    if (dipilihMasihAda) return;

    for (final meja in semua) {
      if (!meja.terpakai) {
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
    if (kode == 404) return 'resource tidak ditemukan (404)';

    String detail = '';
    final isi = e.response?.data;
    if (isi is Map) {
      detail = (isi['message'] ?? isi['error'] ?? isi['msg'] ?? '').toString();
    }
    if (kode != null) {
      return detail.isEmpty
          ? 'server menjawab kode $kode'
          : 'server menjawab kode $kode: $detail';
    }
    return e.message ?? 'kesalahan tidak diketahui';
  }

  // ------------------------------------------------------------
  // MENGUBAH DATA API MENJADI _Meja
  // ------------------------------------------------------------
  dynamic _ambil(Map<String, dynamic> data, List<String> daftarKunci) {
    for (final kunci in daftarKunci) {
      final nilai = data[kunci];
      if (nilai != null && nilai.toString().trim().isNotEmpty) {
        return nilai;
      }
    }
    return null;
  }

  String _teks(Map<String, dynamic> data, List<String> daftarKunci, String bawaan) {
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

    final hanyaAngka = teks.replaceAll(RegExp(r'[^0-9]'), '');
    return int.tryParse(hanyaAngka) ?? bawaan;
  }

  _Meja _ubahJadiMeja(Map<String, dynamic> data, int urutan) {
    final id = _angka(data, ['id', 'meja_id', 'id_meja'], urutan);

    final namaMentah = _teks(
      data,
      ['nama_meja', 'nama', 'name', 'nomor_meja', 'no_meja'],
      'Meja ${_dua(urutan)}',
    );
    final kategoriMentah = _teks(
      data,
      ['tipe_meja', 'kategori', 'tipe', 'jenis', 'type', 'category'],
      'Regular',
    ).toLowerCase();
    final statusMentah = _teks(data, ['status', 'kondisi'], 'tersedia').toLowerCase();

    final adalahVip = kategoriMentah.contains('vip');
    final adalahSnooker = kategoriMentah.contains('snooker');

    final terpakai = statusMentah.contains('terpakai') ||
        statusMentah.contains('dipakai') ||
        statusMentah.contains('penuh') ||
        statusMentah.contains('booked') ||
        statusMentah.contains('occupied');

    final angkaDiNama = RegExp(r'\d+').firstMatch(namaMentah)?.group(0);
    final nomor = _dua(int.tryParse(angkaDiNama ?? '') ?? id);

    final hanyaAngka = RegExp(r'^\d+$').hasMatch(namaMentah);
    String nama;
    if (hanyaAngka) {
      nama = 'Meja $nomor';
    } else if (namaMentah.toLowerCase().contains('meja')) {
      nama = namaMentah;
    } else {
      nama = 'Meja $nomor • $namaMentah';
    }

    String kategori = 'Regular 9ft';
    String kode = 'T-$nomor';
    String badge = 'REGULAR OPEN';
    String ruang = 'Regular Hall';
    String deskripsiBawaan = 'Area tengah aula utama, pencahayaan turnamen tanpa bayangan';
    List<String> fitur = ['LED Tournament Lamp', 'Master Chalk Included', '9 Feet Standard'];
    int hargaBawaan = 55000;

    if (adalahVip) {
      kategori = 'VIP Room';
      kode = 'VIP $nomor';
      badge = 'VIP ROOM A';
      ruang = 'VIP Room A';
      deskripsiBawaan = 'Ruang privat ber-AC dengan sofa mewah & karaoke system';
      fitur = ['Cloth Simonis 860 Blue', 'Aramith Pro Balls', 'Private Restroom'];
      hargaBawaan = 85000;
    } else if (adalahSnooker) {
      kategori = 'Snooker 12ft';
      kode = 'SNK-$nomor';
      badge = 'TOURNAMENT SNOOKER';
      ruang = 'Snooker Zone';
      deskripsiBawaan = 'Standar resmi World Snooker Championship dengan heated slate';
      fitur = ['Strachan 6811 Cloth', 'Steel Block Cushions', 'Precision Laser Level'];
      hargaBawaan = 110000;
    }

    return _Meja(
      id: id,
      kode: kode,
      nama: nama,
      kategori: kategori,
      badge: badge,
      terpakai: terpakai,
      statusTeks: terpakai ? 'Sedang Digunakan' : 'Tersedia',
      deskripsi: _teks(data, ['deskripsi', 'keterangan', 'description'], deskripsiBawaan),
      harga: _angka(
        data,
        ['harga_per_jam', 'tarif_per_jam', 'tarif', 'harga', 'price'],
        hargaBawaan,
      ),
      fitur: fitur,
      ruang: ruang,
    );
  }

  // ------------------------------------------------------------
  // DATA YANG DIPAKAI LAYAR
  // ------------------------------------------------------------
  List<_Meja> get _semuaMeja => _dataApi.isNotEmpty ? _dataApi : _dataContoh;

  bool get _pakaiDataContoh => _dataApi.isEmpty;

  _Meja get _mejaTerpilih {
    final semua = _semuaMeja;
    for (final meja in semua) {
      if (meja.id == _idDipilih) return meja;
    }
    return semua.first;
  }

  List<_Meja> get _mejaTampil {
    if (_kategoriDipilih == 'Semua') return _semuaMeja;
    return _semuaMeja.where((m) => m.kategori == _kategoriDipilih).toList();
  }

  // ------------------------------------------------------------
  // HITUNG HARGA
  // ------------------------------------------------------------
  int _biayaMeja() => _mejaTerpilih.harga * _durasiJam;

  int _biayaTambahan() {
    return (_tambahStik ? _hargaStik : 0) + (_tambahSnack ? _hargaSnack : 0);
  }

  int _subtotal() => _biayaMeja() + _biayaTambahan();

  int _diskon() {
    if (_durasiJam == 2) {
      return (_biayaMeja() * 0.10).round();
    }
    return 0;
  }

  int _totalAkhir() {
    final total = _subtotal() - _diskon();
    return total < 0 ? 0 : total;
  }

  String _rupiah(int jumlah) {
    final digit = jumlah.toString();
    final hasil = StringBuffer();
    for (int i = 0; i < digit.length; i++) {
      if (i > 0 && (digit.length - i) % 3 == 0) {
        hasil.write('.');
      }
      hasil.write(digit[i]);
    }
    return 'Rp ${hasil.toString()}';
  }

  String _rupiahSingkat(int jumlah) {
    if (jumlah >= 1000 && jumlah % 1000 == 0) {
      return 'Rp ${jumlah ~/ 1000}rb';
    }
    return _rupiah(jumlah);
  }

  String _ringkasanPesanan() {
    final bagian = <String>['${_mejaTerpilih.kode} ($_durasiJam Jam)'];
    if (_tambahStik) bagian.add('Stick Carbon');
    if (_tambahSnack) bagian.add('Free-Flow');
    return bagian.join(' + ');
  }

  void _tampilkanPesan(String pesan) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(pesan), behavior: SnackBarBehavior.floating),
    );
  }

  /// ID user: dari akun yang login, kalau tidak ada dari parameter, terakhir 1.
  int _idUser() {
    return AuthSession.userId ??
        int.tryParse('${widget.userId ?? ''}') ??
        1;
  }

  // ------------------------------------------------------------
  // KIRIM BOOKING KE API LALU BUKA HALAMAN PEMBAYARAN BERHASIL
  // ------------------------------------------------------------
  Future<void> _prosesBooking() async {
    final meja = _mejaTerpilih;

    if (_pakaiDataContoh) {
      if (!_apiTersambung) {
        _tampilkanPesan(
          'Data meja belum bisa dimuat dari API. Cek koneksi, lalu tarik layar ke bawah.',
        );
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Meja masih data contoh. Isi dulu resource $_endpointMeja di API.'),
          behavior: SnackBarBehavior.floating,
          action: SnackBarAction(
            label: 'ISI SEKARANG',
            onPressed: _konfirmasiIsiDataMeja,
          ),
        ),
      );
      return;
    }
    if (meja.terpakai) {
      _tampilkanPesan('Meja sedang digunakan, silakan pilih meja yang tersedia.');
      return;
    }

    setState(() => _sedangKirim = true);

    final userId = _idUser();
    final tanggal = _tanggalMain();
    final total = _totalAkhir();
    const metode = 'QRIS'; // kolom metode_bayar maksimal 11 karakter

    try {
      // 1. Buat reservasi
      final reservasiId = await _buatReservasi(
        userId: userId,
        mejaId: meja.id,
        tanggal: tanggal,
        total: total,
      );

      // 2. Catat pembayaran
      try {
        await _dio.post(_endpointPembayaran, data: {
          'reservasi_id': reservasiId,
          'metode_bayar': metode,
          'jumlah_bayar': total,
          'tanggal_bayar': _hariIni(),
          'status_bayar': 'lunas',
        });

        // 3. Ubah status reservasi menjadi lunas
        await _dio.put('$_endpointReservasi/$reservasiId', data: {
          'user_id': userId,
          'meja_id': meja.id,
          'tanggal_main': tanggal,
          'jam_mulai': _jamMulai,
          'durasi_jam': _durasiJam,
          'total_harga': total,
          'status': 'paid',
        });

        // 4. Catat riwayat
        await _dio.post(_endpointRiwayat, data: {
          'user_id': userId,
          'meja_id': meja.id,
          'reservasi_id': reservasiId,
          'tanggal_main': tanggal,
          'durasi_jam': _durasiJam,
          'total_bayar': total,
          'metode_bayar': metode,
          'status': 'selesai',
        });
      } on DioException catch (e) {
        _tampilkanPesan(
          'Booking tersimpan, tetapi pembayaran/riwayat gagal: ${_jelaskanError(e)}',
        );
      }

      if (!mounted) return;
      await _muatMeja();
      if (!mounted) return;

      widget.onBookingSuccess?.call();

      // 5. Buka halaman Pembayaran Berhasil
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => PaymentSuccessPage(
            reservasiId: reservasiId,
            perlengkapan: _teksPerlengkapan(),
            perlengkapanDetail: _detailPerlengkapan(),
          ),
        ),
      );
    } on DioException catch (e) {
      if (!mounted) return;
      _tampilkanDialog('Booking Gagal', _jelaskanError(e));
    } catch (e) {
      if (!mounted) return;
      _tampilkanDialog('Booking Gagal', '$e'.replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() => _sedangKirim = false);
      }
    }
  }

  String _hariIni() {
    final n = DateTime.now();
    return '${n.year}-${_dua(n.month)}-${_dua(n.day)}';
  }

  String? _teksPerlengkapan() {
    if (_tambahStik && _tambahSnack) return 'Cue Stick Carbon + Free-Flow';
    if (_tambahStik) return '1x Sewa Cue Stick Custom Carbon';
    if (_tambahSnack) return 'Paket Free-Flow Lemon Tea & Snack';
    return null;
  }

  String? _detailPerlengkapan() {
    final bagian = <String>[];
    if (_tambahStik) bagian.add('Stick (+Rp 15.000)');
    if (_tambahSnack) bagian.add('Free-Flow (+Rp 20.000)');
    return bagian.isEmpty ? null : bagian.join(' • ');
  }

  /// POST /reservasi, lalu kembalikan id reservasi yang baru dibuat.
  Future<int> _buatReservasi({
    required int userId,
    required int mejaId,
    required String tanggal,
    required int total,
  }) async {
    final respon = await _dio.post(_endpointReservasi, data: {
      'user_id': userId,
      'meja_id': mejaId,
      'tanggal_main': tanggal,
      'jam_mulai': _jamMulai,
      'durasi_jam': _durasiJam,
      'total_harga': total,
      'status': 'pending',
    });

    // Coba baca id dari jawaban POST.
    dynamic data = respon.data;
    if (data is Map && data['data'] is Map) data = data['data'];
    if (data is Map) {
      final id = int.tryParse('${data['id']}');
      if (id != null && id > 0) return id;
    }

    // Cadangan: cari reservasi terakhir milik user ini pada meja dan jam yang sama.
    final semua = await _dio.get(_endpointReservasi);
    dynamic isi = semua.data;
    if (isi is Map && isi['data'] is List) isi = isi['data'];
    if (isi is List) {
      for (int i = isi.length - 1; i >= 0; i--) {
        final r = isi[i];
        if (r is Map &&
            '${r['user_id']}' == '$userId' &&
            '${r['meja_id']}' == '$mejaId' &&
            '${r['jam_mulai']}' == _jamMulai &&
            '${r['tanggal_main']}'.startsWith(tanggal)) {
          final id = int.tryParse('${r['id']}');
          if (id != null) return id;
        }
      }
    }
    throw Exception('Booking terkirim, tetapi ID reservasi tidak ditemukan.');
  }

  // ------------------------------------------------------------
  // ISI DATA MEJA CONTOH KE API
  // ------------------------------------------------------------
  Map<String, dynamic> _dataBarisMeja(_Meja meja) {
    return {
      'no_meja': _dua(meja.id),
      'tipe_meja': meja.kategori,
      'harga_per_jam': meja.harga,
      'status': meja.terpakai ? 'terpakai' : 'tersedia',
    };
  }

  Future<void> _konfirmasiIsiDataMeja() async {
    final lanjut = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Isi Data Meja Contoh?'),
        content: Text(
          'Aplikasi akan menambahkan ${_dataContoh.length} meja contoh ke resource $_endpointMeja di API dosen. Lakukan hanya sekali.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Isi Sekarang'),
          ),
        ],
      ),
    );

    if (lanjut == true && mounted) {
      await _isiDataMejaContoh();
    }
  }

  Future<void> _isiDataMejaContoh() async {
    setState(() => _sedangIsiData = true);

    int berhasil = 0;
    String? pesanGagal;

    for (final meja in _dataContoh) {
      try {
        await _dio.post(_endpointMeja, data: _dataBarisMeja(meja));
        berhasil++;
      } on DioException catch (e) {
        pesanGagal = _jelaskanError(e);
        break;
      } catch (e) {
        pesanGagal = 'Terjadi kesalahan: $e';
        break;
      }
    }

    if (!mounted) return;
    setState(() => _sedangIsiData = false);

    await _muatMeja();
    if (!mounted) return;

    if (berhasil == _dataContoh.length) {
      _tampilkanDialog(
        'Berhasil',
        '$berhasil meja contoh sudah ditambahkan ke API. Sekarang kamu bisa melakukan booking.',
      );
    } else if (berhasil > 0) {
      _tampilkanDialog(
        'Sebagian Berhasil',
        '$berhasil dari ${_dataContoh.length} meja ditambahkan. ${pesanGagal ?? ''}',
      );
    } else {
      _tampilkanDialog(
        'Gagal Mengisi Data',
        'Alasan: ${pesanGagal ?? 'tidak diketahui'}.',
      );
    }
  }

  void _tampilkanDialog(String judul, String pesan) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(judul),
        content: Text(pesan),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // TAMPILAN
  // ============================================================
  @override
  Widget build(BuildContext context) {
    return Container(
      color: _bgPage,
      child: Column(
        children: [
          Expanded(
            child: RefreshIndicator(
              color: _biru,
              onRefresh: _muatMeja,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 18),
                children: [
                  _buildKartuOutlet(),
                  const SizedBox(height: 6),
                  _buildInfoApi(),
                  const SizedBox(height: 10),
                  _buildPilihTanggal(),
                  const SizedBox(height: 14),
                  _buildKategori(),
                  const SizedBox(height: 12),
                  _buildIsiDaftarMeja(),
                  const SizedBox(height: 4),
                  _buildDurasiDanJam(),
                  const SizedBox(height: 14),
                  _buildPelengkap(),
                  const SizedBox(height: 12),
                  _buildKebijakan(),
                ],
              ),
            ),
          ),
          _buildBarBayar(),
        ],
      ),
    );
  }

  // ---------- Kartu outlet ----------
  Widget _buildKartuOutlet() {
    final tersedia = _semuaMeja.where((m) => !m.terpakai).length;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _kartu,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _garis),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: _biruMuda,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.storefront_outlined, color: _biru, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Billiardz Senayan, Lt. 3',
                  style: TextStyle(
                    color: _teksUtama,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: _biruMuda,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.circle, size: 6, color: _biru),
                          SizedBox(width: 4),
                          Text(
                            '1.2 km',
                            style: TextStyle(
                              color: _biru,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.access_time, size: 13, color: _teksKedua),
                        SizedBox(width: 3),
                        Text(
                          'Buka sampai 02:00 WIB',
                          style: TextStyle(color: _teksKedua, fontSize: 11),
                        ),
                      ],
                    ),
                    Text(
                      '• $tersedia Meja Siap',
                      style: const TextStyle(
                        color: _biru,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: _muatMeja,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: _garis),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Ganti',
                    style: TextStyle(
                      color: _biru,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(width: 4),
                  Icon(Icons.swap_horiz, size: 15, color: _biru),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoApi() {
    String teks;
    Color warna;
    IconData ikon;
    bool tampilTombol = false;

    if (_sedangMuat) {
      teks = 'Memuat data meja dari API...';
      warna = _teksKedua;
      ikon = Icons.sync;
    } else if (_pesanError != null) {
      teks = 'Gagal memuat dari API: $_pesanError. Menampilkan data contoh. Tarik layar ke bawah untuk mencoba lagi.';
      warna = const Color(0xFFDC2626);
      ikon = Icons.error_outline;
    } else if (_apiTersambung && _pakaiDataContoh) {
      teks = 'API tersambung, tapi resource $_endpointMeja masih kosong. Menampilkan data contoh (belum bisa dibooking).';
      warna = const Color(0xFFB45309);
      ikon = Icons.info_outline;
      tampilTombol = true;
    } else if (_apiTersambung) {
      teks = 'Terhubung ke API • ${_dataApi.length} meja dimuat';
      warna = const Color(0xFF16A34A);
      ikon = Icons.check_circle_outline;
    } else {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(ikon, size: 14, color: warna),
              const SizedBox(width: 6),
              Expanded(
                child: Text(teks, style: TextStyle(fontSize: 10.5, color: warna)),
              ),
            ],
          ),
          if (tampilTombol) ...[
            const SizedBox(height: 8),
            SizedBox(
              height: 38,
              child: OutlinedButton.icon(
                onPressed: _sedangIsiData ? null : _konfirmasiIsiDataMeja,
                icon: _sedangIsiData
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(strokeWidth: 2, color: _biru),
                      )
                    : const Icon(Icons.add_circle_outline, size: 16, color: _biru),
                label: Text(
                  _sedangIsiData ? 'Mengisi data...' : 'Isi Data Meja Contoh ke API',
                  style: const TextStyle(
                    color: _biru,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: _biru),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ---------- Pilih tanggal ----------
  Widget _buildPilihTanggal() {
    final awal = _daftarHari.first;
    final labelBulan = '${_namaBulanPenuh[awal.month - 1]} ${awal.year}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Row(
              children: [
                Icon(Icons.calendar_today_outlined, size: 16, color: _biru),
                SizedBox(width: 6),
                Text(
                  'Pilih Tanggal Main',
                  style: TextStyle(
                    color: _teksUtama,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            Text(
              labelBulan,
              style: const TextStyle(color: _teksKedua, fontSize: 11.5),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 76,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _daftarHari.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final tanggal = _daftarHari[index];
              final dipilih = _hariIndex == index;

              return GestureDetector(
                onTap: () {
                  setState(() {
                    _hariIndex = index;
                    if (_jamSudahLewat(_jamMulai)) {
                      _pilihJamPertama();
                    }
                  });
                },
                child: Container(
                  width: 66,
                  decoration: BoxDecoration(
                    color: dipilih ? _biru : _kartu,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: dipilih ? _biru : _garis),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _labelHari(tanggal, index),
                        style: TextStyle(
                          color: dipilih ? Colors.white70 : _teksKedua,
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${tanggal.day}',
                        style: TextStyle(
                          color: dipilih ? Colors.white : _teksUtama,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        _namaHariPendek[tanggal.weekday - 1],
                        style: TextStyle(
                          color: dipilih ? Colors.white70 : _teksKedua,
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

  // ---------- Kategori meja ----------
  Widget _buildKategori() {
    final semua = _semuaMeja;

    int hitung(String kategori) {
      if (kategori == 'Semua') return semua.length;
      return semua.where((m) => m.kategori == kategori).length;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(Icons.filter_alt_outlined, size: 16, color: _biru),
                SizedBox(width: 6),
                Text(
                  'Kategori Meja',
                  style: TextStyle(
                    color: _teksUtama,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            Row(
              children: [
                Icon(Icons.circle, size: 7, color: _biru),
                SizedBox(width: 3),
                Text('Tersedia', style: TextStyle(color: _teksKedua, fontSize: 10.5)),
                SizedBox(width: 8),
                Icon(Icons.circle, size: 7, color: Color(0xFFCBD5E1)),
                SizedBox(width: 3),
                Text('Penuh', style: TextStyle(color: _teksKedua, fontSize: 10.5)),
              ],
            ),
          ],
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: _daftarKategori.map((kategori) {
              final dipilih = _kategoriDipilih == kategori;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: GestureDetector(
                  onTap: () => setState(() => _kategoriDipilih = kategori),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: dipilih ? _biru : _kartu,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: dipilih ? _biru : _garis),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          kategori,
                          style: TextStyle(
                            color: dipilih ? Colors.white : _teksUtama,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                          decoration: BoxDecoration(
                            color: dipilih
                                ? Colors.white.withValues(alpha: 0.2)
                                : _lembut,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '${hitung(kategori)}',
                            style: TextStyle(
                              color: dipilih ? Colors.white : _teksKedua,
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

  // ---------- Daftar meja ----------
  Widget _buildIsiDaftarMeja() {
    if (_sedangMuat && _dataApi.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(child: CircularProgressIndicator(color: _biru)),
      );
    }

    final daftar = _mejaTampil;
    if (daftar.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: _kartu,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _garis),
        ),
        child: const Text(
          'Tidak ada meja pada kategori ini.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, color: _teksKedua),
        ),
      );
    }

    return Column(children: daftar.map(_buildKartuMeja).toList());
  }

  Widget _buildKartuMeja(_Meja meja) {
    final dipilih = meja.id == _idDipilih;
    final terpakai = meja.terpakai;

    return GestureDetector(
      onTap: terpakai ? null : () => setState(() => _idDipilih = meja.id),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: dipilih
              ? const Color(0xFFF4F5FF)
              : (terpakai ? const Color(0xFFF9FAFC) : _kartu),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: dipilih ? _biru : _garis,
            width: dipilih ? 1.8 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Flexible(
                  child: _labelKecil(meja.badge, _biruMuda, _biru, 10, FontWeight.w800),
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: _labelKecil(
                    '• ${meja.statusTeks}',
                    terpakai ? const Color(0xFFFEE2E2) : _lembut,
                    terpakai ? const Color(0xFFDC2626) : _biru,
                    10,
                    FontWeight.w700,
                  ),
                ),
                const Spacer(),
                if (!terpakai)
                  Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: dipilih ? _biru : Colors.transparent,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: dipilih ? _biru : const Color(0xFFCBD5E1),
                        width: 1.5,
                      ),
                    ),
                    child: dipilih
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
                        meja.nama,
                        style: TextStyle(
                          color: terpakai ? _teksKedua : _teksUtama,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        meja.deskripsi,
                        style: const TextStyle(color: _teksKedua, fontSize: 11.5),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      _rupiahSingkat(meja.harga),
                      style: TextStyle(
                        color: dipilih ? _biru : _teksUtama,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const Text(
                      '/ jam main',
                      style: TextStyle(color: _teksKedua, fontSize: 10.5),
                    ),
                  ],
                ),
              ],
            ),
            if (meja.kategori == 'VIP Room') _buildGambarMeja(),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: meja.fitur.map((f) => _labelBergaris(f)).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGambarMeja() {
    return Container(
      margin: const EdgeInsets.only(top: 12),
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: _hijauFelt,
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
              _bola('1', const Color(0xFFFACC15), Colors.black),
              const SizedBox(width: 6),
              _bola('3', const Color(0xFFEF4444), Colors.white),
              const SizedBox(width: 6),
              _bola('8', const Color(0xFF111827), Colors.white),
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

  Widget _bola(String angka, Color latar, Color warnaTeks) {
    return Container(
      width: 18,
      height: 18,
      decoration: BoxDecoration(color: latar, shape: BoxShape.circle),
      alignment: Alignment.center,
      child: Text(
        angka,
        style: TextStyle(
          color: warnaTeks,
          fontSize: 9.5,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  Widget _labelKecil(
    String teks,
    Color latar,
    Color warnaTeks,
    double ukuran,
    FontWeight berat,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: latar,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        teks,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(color: warnaTeks, fontSize: ukuran, fontWeight: berat),
      ),
    );
  }

  Widget _labelBergaris(String teks) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: _kartu,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: _garis),
      ),
      child: Text(
        teks,
        style: const TextStyle(
          color: _teksKedua,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  // ---------- Durasi dan jam main ----------
  Widget _buildDurasiDanJam() {
    final meja = _mejaTerpilih;
    final jamSelesai = _jamSelesai();

    const pilihanDurasi = [
      [1, '1 Jam', 'Reguler'],
      [2, '2 Jam', 'Hemat 10%'],
      [3, '3 Jam', 'Free 1 Minuman'],
      [4, 'Paket 4 Jam', 'Paket Malam'],
    ];

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _kartu,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _garis),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Flexible(
                child: Row(
                  children: [
                    Icon(Icons.schedule_outlined, size: 17, color: _biru),
                    SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'Pilihan Durasi & Waktu Main',
                        style: TextStyle(
                          color: _teksUtama,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _labelKecil('${meja.kode} Terpilih', _biruMuda, _biru, 10.5, FontWeight.w700),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'DURASI BERMAIN',
            style: TextStyle(
              color: _teksKedua,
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
              mainAxisExtent: 52,
            ),
            itemCount: pilihanDurasi.length,
            itemBuilder: (context, index) {
              final pilihan = pilihanDurasi[index];
              final jam = pilihan[0] as int;
              final judul = pilihan[1] as String;
              final tag = pilihan[2] as String;
              final aktif = _durasiJam == jam;
              final tagHemat = tag == 'Hemat 10%';

              return GestureDetector(
                onTap: () => setState(() => _durasiJam = jam),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: aktif ? const Color(0xFFECEEFF) : _bgPage,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: aktif ? _biru : _garis,
                      width: aktif ? 1.5 : 1,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          judul,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: aktif ? _biru : _teksUtama,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                          decoration: BoxDecoration(
                            color: tagHemat ? _biru : Colors.white,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            tag,
                            maxLines: 2,
                            textAlign: TextAlign.center,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: tagHemat ? Colors.white : _biru,
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                            ),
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
                  color: _teksKedua,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.4,
                ),
              ),
              Text(
                'Zona WIB (Jakarta)',
                style: TextStyle(color: _teksKedua, fontSize: 10.5),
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
              mainAxisExtent: 56,
            ),
            itemCount: _daftarJam.length,
            itemBuilder: (context, index) {
              final jam = _daftarJam[index];
              final lewat = _jamSudahLewat(jam);
              final dipilih = _jamMulai == jam && !lewat;

              String keterangan = 'TERSEDIA';
              if (lewat) keterangan = 'LEWAT';
              if (dipilih) keterangan = 'DIPILIH';

              return GestureDetector(
                onTap: lewat ? null : () => setState(() => _jamMulai = jam),
                child: Container(
                  decoration: BoxDecoration(
                    color: dipilih
                        ? _biru
                        : (lewat ? const Color(0xFFF8FAFC) : _bgPage),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: dipilih ? _biru : _garis),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        jam,
                        style: TextStyle(
                          color: dipilih
                              ? Colors.white
                              : (lewat ? const Color(0xFF94A3B8) : _teksUtama),
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        keterangan,
                        style: TextStyle(
                          color: dipilih
                              ? Colors.white70
                              : (lewat ? const Color(0xFFCBD5E1) : _biru),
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
              border: Border.all(color: _garis),
            ),
            child: Row(
              children: [
                const Icon(Icons.verified_outlined, size: 18, color: _biru),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Jadwal Sesi Terpilih:',
                        style: TextStyle(color: _teksKedua, fontSize: 10.5),
                      ),
                      Text(
                        '$_jamMulai - $jamSelesai WIB ($_durasiJam Jam Sesi)',
                        style: const TextStyle(
                          color: _teksUtama,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                _labelKecil(meja.ruang, _biruMuda, _biru, 10, FontWeight.w700),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------- Pelengkap sesi ----------
  Widget _buildPelengkap() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _kartu,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _garis),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Row(
                  children: [
                    Icon(Icons.room_service_outlined, size: 17, color: _biru),
                    SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'Pelengkap Sesi Permainan',
                        style: TextStyle(
                          color: _teksUtama,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8),
              Text('Opsional', style: TextStyle(color: _teksKedua, fontSize: 11)),
            ],
          ),
          const SizedBox(height: 10),
          _buildBarisTambahan(
            dicentang: _tambahStik,
            onUbah: (nilai) => setState(() => _tambahStik = nilai ?? false),
            judul: 'Sewa Cue Stick Custom Carbon',
            keterangan: 'Predator Revo shaft, presisi tembakan maksimal',
            harga: '+Rp 15.000',
          ),
          const SizedBox(height: 8),
          _buildBarisTambahan(
            dicentang: _tambahSnack,
            onUbah: (nilai) => setState(() => _tambahSnack = nilai ?? false),
            judul: 'Paket Free-Flow Lemon Tea & Snack',
            keterangan: 'Refill sepuasnya untuk 4 orang pemain',
            harga: '+Rp 20.000',
          ),
        ],
      ),
    );
  }

  Widget _buildBarisTambahan({
    required bool dicentang,
    required ValueChanged<bool?> onUbah,
    required String judul,
    required String keterangan,
    required String harga,
  }) {
    return GestureDetector(
      onTap: () => onUbah(!dicentang),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: dicentang ? const Color(0xFFF4F5FF) : _bgPage,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: dicentang ? _biru.withValues(alpha: 0.4) : _garis,
          ),
        ),
        child: Row(
          children: [
            Checkbox(
              value: dicentang,
              onChanged: onUbah,
              activeColor: _biru,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    judul,
                    style: const TextStyle(
                      color: _teksUtama,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    keterangan,
                    style: const TextStyle(color: _teksKedua, fontSize: 10.5),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Text(
              harga,
              style: const TextStyle(
                color: _biru,
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------- Kebijakan ----------
  Widget _buildKebijakan() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _kartu,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _garis),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, size: 16, color: _biru),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'Meja otomatis ditahan selama 15 menit setelah waktu mulai. Pembatalan gratis s/d 1 jam sebelum sesi.',
              style: TextStyle(color: _teksKedua, fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }

  // ---------- Bar total dan tombol bayar ----------
  Widget _buildBarBayar() {
    final subtotal = _subtotal();
    final diskon = _diskon();
    final total = _totalAkhir();

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
      decoration: BoxDecoration(
        color: _kartu,
        border: const Border(top: BorderSide(color: _garis)),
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
                Wrap(
                  spacing: 6,
                  runSpacing: 2,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    const Text(
                      'Total Estimasi',
                      style: TextStyle(color: _teksKedua, fontSize: 10.5),
                    ),
                    if (diskon > 0)
                      _labelKecil(
                        'Hemat ${_rupiahSingkat(diskon)}',
                        _biruMuda,
                        _biru,
                        9.5,
                        FontWeight.w800,
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                Wrap(
                  spacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      _rupiah(total),
                      style: const TextStyle(
                        color: _biru,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (diskon > 0)
                      Text(
                        _rupiah(subtotal),
                        style: const TextStyle(
                          color: _teksKedua,
                          fontSize: 11,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                  ],
                ),
                Text(
                  _ringkasanPesanan(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: _teksKedua, fontSize: 10),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          ElevatedButton(
            onPressed: _sedangKirim ? null : _prosesBooking,
            style: ElevatedButton.styleFrom(
              backgroundColor: _biru,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: _sedangKirim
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
                        style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800),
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
}