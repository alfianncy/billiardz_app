import 'package:flutter/material.dart';

// ============================================================
// LOGO BILLIARDZ
//
// Logo digambar langsung dengan kode (tidak butuh file gambar):
// lingkaran biru, bola 8 yang mengkilap, bola kuning kecil,
// dan stik biliar yang masuk dari pojok kiri bawah.
//
// Cara pakai:
//   const BilliardzLogo(ukuran: 64)                             // logo saja
//   const BilliardzLogo(ukuran: 88, tampilNama: true)           // logo + nama di bawah
//   const BilliardzLogo(ukuran: 32, tampilNama: true, horizontal: true)  // nama di samping
//
// Letakkan di: lib/features/billiard_booking/presentation/pages/billiardz_logo.dart
// ============================================================

class BilliardzLogo extends StatelessWidget {
  /// Lebar dan tinggi logo.
  final double ukuran;

  /// Tampilkan tulisan "BILLIARDZ" bersama logo.
  final bool tampilNama;

  /// Kalau true, tulisan ada di samping kanan logo (bukan di bawahnya).
  final bool horizontal;

  /// Warna tulisan "BILLIARDZ".
  final Color warnaNama;

  const BilliardzLogo({
    super.key,
    this.ukuran = 64,
    this.tampilNama = false,
    this.horizontal = false,
    this.warnaNama = const Color(0xFF111318),
  });

  @override
  Widget build(BuildContext context) {
    // Logo bulat dengan bayangan biru lembut.
    final logo = Container(
      width: ukuran,
      height: ukuran,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0A14E6).withValues(alpha: 0.30),
            blurRadius: ukuran * 0.25,
            offset: Offset(0, ukuran * 0.08),
          ),
        ],
      ),
      child: CustomPaint(
        size: Size(ukuran, ukuran),
        painter: _PelukisLogo(),
      ),
    );

    if (!tampilNama) {
      return logo;
    }

    // Logo dan nama berdampingan.
    if (horizontal) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          logo,
          SizedBox(width: ukuran * 0.30),
          Text(
            'BILLIARDZ',
            style: TextStyle(
              color: warnaNama,
              fontSize: ukuran * 0.55,
              fontWeight: FontWeight.w900,
              letterSpacing: ukuran * 0.02,
            ),
          ),
        ],
      );
    }

    // Logo di atas, nama di bawah.
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        logo,
        SizedBox(height: ukuran * 0.16),
        Text(
          'BILLIARDZ',
          style: TextStyle(
            color: warnaNama,
            fontSize: ukuran * 0.20,
            fontWeight: FontWeight.w900,
            letterSpacing: ukuran * 0.03,
          ),
        ),
      ],
    );
  }
}

/// Menggambar logo di atas kanvas.
class _PelukisLogo extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final kotak = Offset.zero & size;
    final lingkaran = Path()..addOval(kotak);

    // 1. Latar lingkaran biru bergradasi.
    canvas.drawPath(
      lingkaran,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF3340FF), Color(0xFF0A14E6), Color(0xFF050A8F)],
        ).createShader(kotak),
    );

    // Gambar berikutnya dipotong mengikuti bentuk lingkaran.
    canvas.save();
    canvas.clipPath(lingkaran);

    // 2. Stik biliar (masuk dari pojok kiri bawah).
    final awalStik = Offset(s * 0.06, s * 0.94);
    final akhirStik = Offset(s * 0.36, s * 0.64);
    final tebalStik = s * 0.055;

    // Badan stik (krem).
    canvas.drawLine(
      awalStik,
      akhirStik,
      Paint()
        ..color = const Color(0xFFF2DFB8)
        ..strokeWidth = tebalStik
        ..strokeCap = StrokeCap.round,
    );
    // Pegangan (cokelat), setengah bagian bawah.
    canvas.drawLine(
      awalStik,
      Offset.lerp(awalStik, akhirStik, 0.45)!,
      Paint()
        ..color = const Color(0xFF8A5A2B)
        ..strokeWidth = tebalStik
        ..strokeCap = StrokeCap.butt,
    );
    // Ujung stik (biru muda, seperti kapur).
    canvas.drawLine(
      Offset.lerp(awalStik, akhirStik, 0.88)!,
      akhirStik,
      Paint()
        ..color = const Color(0xFF9FD0FF)
        ..strokeWidth = tebalStik
        ..strokeCap = StrokeCap.round,
    );

    // 3. Bola kuning kecil di kanan bawah.
    final pusatKuning = Offset(s * 0.76, s * 0.76);
    final radiusKuning = s * 0.10;
    canvas.drawCircle(
      pusatKuning,
      radiusKuning,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.4, -0.45),
          radius: 1.0,
          colors: [Color(0xFFFFE66D), Color(0xFFF5B700), Color(0xFFC48A00)],
          stops: [0.0, 0.6, 1.0],
        ).createShader(Rect.fromCircle(center: pusatKuning, radius: radiusKuning)),
    );
    canvas.drawCircle(
      pusatKuning,
      radiusKuning * 0.38,
      Paint()..color = Colors.white,
    );

    // 4. Bola 8 (hitam) di tengah atas.
    final pusat = Offset(s * 0.58, s * 0.42);
    final radius = s * 0.27;

    // Bayangan di bawah bola.
    canvas.drawCircle(
      pusat + Offset(0, s * 0.035),
      radius,
      Paint()
        ..color = Colors.black.withValues(alpha: 0.28)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, s * 0.03),
    );

    // Badan bola.
    canvas.drawCircle(
      pusat,
      radius,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.4, -0.45),
          radius: 1.0,
          colors: [Color(0xFF555B73), Color(0xFF0E1018), Color(0xFF000000)],
          stops: [0.0, 0.6, 1.0],
        ).createShader(Rect.fromCircle(center: pusat, radius: radius)),
    );

    // Lingkaran putih untuk angka 8.
    final pusatAngka = pusat + Offset(radius * 0.05, radius * 0.05);
    canvas.drawCircle(pusatAngka, radius * 0.50, Paint()..color = Colors.white);

    // Angka 8.
    final angka = TextPainter(
      text: TextSpan(
        text: '8',
        style: TextStyle(
          color: Colors.black,
          fontSize: radius * 0.66,
          fontWeight: FontWeight.w900,
          height: 1.0,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    angka.paint(
      canvas,
      pusatAngka - Offset(angka.width / 2, angka.height / 2),
    );

    // Kilau cahaya di kiri atas bola.
    canvas.save();
    canvas.translate(
      pusat.dx - radius * 0.40,
      pusat.dy - radius * 0.46,
    );
    canvas.rotate(-0.6);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset.zero,
        width: radius * 0.46,
        height: radius * 0.26,
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.55),
    );
    canvas.restore();

    canvas.restore();

    // 5. Garis tepi putih tipis.
    canvas.drawCircle(
      Offset(s / 2, s / 2),
      s / 2 - s * 0.012,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.024
        ..color = Colors.white.withValues(alpha: 0.35),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}