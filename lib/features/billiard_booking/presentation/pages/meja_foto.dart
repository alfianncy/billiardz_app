import 'package:flutter/material.dart';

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
  double? width,
  double? height,
  double radius = 12,
}) {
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
}