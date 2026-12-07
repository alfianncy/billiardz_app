import 'package:flutter/material.dart';

<<<<<<< HEAD
/// Pilih foto meja berdasarkan kategori/nama meja.
String pathFotoMeja(String teks, {int id = 0}) {
  final s = teks.toLowerCase();
  if (s.contains('vip')) return 'assets/images/meja_vip_room.jpg';
  if (s.contains('snooker')) return 'assets/images/meja_hijau_kosong.jpg';
  return 'assets/images/meja_biru_ungu.jpg';
}

/// Foto meja siap pakai di halaman mana pun.
Widget fotoMejaKartu(
  String teks, {
  int id = 0,
=======
/// Daftar foto yang dicoba berurutan sampai ada yang berhasil dimuat.
const List<String> _fotoVip = [
  'assets/images/meja_vip_room.jpg',
  'assets/images/meja_vip.png',
];

const List<String> _fotoSnooker = [
  'assets/images/meja_biru_ungu.jpg',
  'assets/images/meja_snooker.png',
];

const List<String> _fotoRegular = [
  'assets/images/meja_hijau_kosong.jpg',
  'assets/images/meja_reguler.png',
  'assets/images/meja_brick.jpg',
  'assets/images/meja_maroon.jpg',
  'assets/images/meja_lounge.png',
  'assets/images/meja_dark_lounge.jpg',
  'assets/images/meja_bar_pinball.jpg',
];

/// Menentukan daftar kandidat foto dari teks tipe meja dan id meja.
List<String> _kandidat(String teks, int? id) {
  final t = teks.toLowerCase();
  if (t.contains('vip')) return _fotoVip;
  if (t.contains('snooker')) return _fotoSnooker;

  // Meja regular: pilih foto berdasarkan id supaya tiap meja beda,
  // lalu sisanya jadi cadangan.
  final mulai = (id ?? 0).abs() % _fotoRegular.length;
  return [
    ..._fotoRegular.sublist(mulai),
    ..._fotoRegular.sublist(0, mulai),
  ];
}

/// Foto meja billiard. Dipanggil di banyak halaman:
/// fotoMejaKartu('VIP Room', id: 1, width: 80, height: 80)
Widget fotoMejaKartu(
  String teks, {
  int? id,
>>>>>>> 09552cd (contoh)
  double? width,
  double? height,
  double radius = 12,
}) {
<<<<<<< HEAD
  return ClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: SizedBox(
      width: width,
      height: height,
      child: Image.asset(
        pathFotoMeja(teks, id: id),
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Container(
          color: const Color(0xFFE3E7F2),
          child: const Icon(Icons.image_not_supported_outlined),
        ),
      ),
    ),
  );
=======
  return _FotoMeja(
    kandidat: _kandidat(teks, id),
    width: width,
    height: height,
    radius: radius,
  );
}

class _FotoMeja extends StatefulWidget {
  final List<String> kandidat;
  final double? width;
  final double? height;
  final double radius;

  const _FotoMeja({
    required this.kandidat,
    required this.width,
    required this.height,
    required this.radius,
  });

  @override
  State<_FotoMeja> createState() => _FotoMejaState();
}

class _FotoMejaState extends State<_FotoMeja> {
  int _indeks = 0;

  Widget _placeholder() {
    return Container(
      color: const Color(0xFFE2E5F2),
      alignment: Alignment.center,
      child: const Icon(
        Icons.image_not_supported_outlined,
        color: Colors.white,
        size: 28,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Widget isi;

    if (_indeks >= widget.kandidat.length) {
      isi = _placeholder();
    } else {
      isi = Image.asset(
        widget.kandidat[_indeks],
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (context, error, stack) {
          // Foto ini tidak ada: coba kandidat berikutnya.
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) setState(() => _indeks++);
          });
          return _placeholder();
        },
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(widget.radius),
      child: SizedBox(width: widget.width, height: widget.height, child: isi),
    );
  }
>>>>>>> 09552cd (contoh)
}