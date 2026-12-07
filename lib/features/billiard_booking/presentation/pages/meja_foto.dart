import 'package:flutter/material.dart';

/// Daftar foto VIP.
const List<String> _fotoVip = [
  'assets/images/meja_vip_room.jpg',
  'assets/images/meja_vip.png',
];

/// Daftar foto Snooker.
const List<String> _fotoSnooker = [
  'assets/images/meja_biru_ungu.jpg',
  'assets/images/meja_snooker.png',
];

/// Daftar foto Regular.
const List<String> _fotoRegular = [
  'assets/images/meja_hijau_kosong.jpg',
  'assets/images/meja_reguler.png',
  'assets/images/meja_brick.jpg',
  'assets/images/meja_maroon.jpg',
  'assets/images/meja_lounge.png',
  'assets/images/meja_dark_lounge.jpg',
  'assets/images/meja_bar_pinball.jpg',
];

/// Menentukan daftar kandidat foto.
List<String> _kandidat(String teks, int? id) {
  final t = teks.toLowerCase();

  if (t.contains('vip')) return _fotoVip;
  if (t.contains('snooker')) return _fotoSnooker;

  final mulai = (id ?? 0).abs() % _fotoRegular.length;

  return [
    ..._fotoRegular.sublist(mulai),
    ..._fotoRegular.sublist(0, mulai),
  ];
}

/// Widget untuk mencoba foto secara berurutan.
Widget _gambarDenganCadangan(
  List<String> foto, {
  int index = 0,
}) {
  if (index >= foto.length) {
    return Container(
      color: const Color(0xFFE3E7F2),
      child: const Center(
        child: Icon(Icons.image_not_supported_outlined),
      ),
    );
  }

  return Image.asset(
    foto[index],
    fit: BoxFit.cover,
    errorBuilder: (_, __, ___) {
      return _gambarDenganCadangan(
        foto,
        index: index + 1,
      );
    },
  );
}

/// Foto meja billiard.
Widget fotoMejaKartu(
  String teks, {
  int? id,
  double? width,
  double? height,
  double radius = 12,
}) {
  return ClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: SizedBox(
      width: width,
      height: height,
      child: _gambarDenganCadangan(
        _kandidat(teks, id),
      ),
    ),
  );
}
