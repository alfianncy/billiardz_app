class Perpanjangan {
  final int? id;
  final int booking_id;
  final int tambahan_jam;
  final int biaya_tambahan;
  final String jam_selesai_baru;
  final String tanggal_perpanjangan;
  final String status;

  const Perpanjangan({
    this.id,
    required this.booking_id,
    required this.tambahan_jam,
    required this.biaya_tambahan,
    required this.jam_selesai_baru,
    required this.tanggal_perpanjangan,
    required this.status,
  });

  static int _parseInt(dynamic value, {int fallback = 0}) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? fallback;
    return fallback;
  }

  static int? _parseNullableInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }

  factory Perpanjangan.fromMap(Map<String, dynamic> map) {
    return Perpanjangan(
      id: _parseNullableInt(map['id']),
      booking_id: _parseInt(map['booking_id']),
      tambahan_jam: _parseInt(map['tambahan_jam'], fallback: 1),
      biaya_tambahan: _parseInt(map['biaya_tambahan']),
      jam_selesai_baru: (map['jam_selesai_baru'] ?? '').toString(),
      tanggal_perpanjangan: (map['tanggal_perpanjangan'] ?? '').toString(),
      status: (map['status'] ?? 'active').toString(),
    );
  }

  factory Perpanjangan.fromJson(Map<String, dynamic> json) =>
      Perpanjangan.fromMap(json);

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'booking_id': booking_id,
        'tambahan_jam': tambahan_jam,
        'biaya_tambahan': biaya_tambahan,
        'jam_selesai_baru': jam_selesai_baru,
        'tanggal_perpanjangan': tanggal_perpanjangan,
        'status': status,
      };

  Map<String, dynamic> toJson() => toMap();

  Perpanjangan copyWith({
    int? id,
    int? booking_id,
    int? tambahan_jam,
    int? biaya_tambahan,
    String? jam_selesai_baru,
    String? tanggal_perpanjangan,
    String? status,
  }) {
    return Perpanjangan(
      id: id ?? this.id,
      booking_id: booking_id ?? this.booking_id,
      tambahan_jam: tambahan_jam ?? this.tambahan_jam,
      biaya_tambahan: biaya_tambahan ?? this.biaya_tambahan,
      jam_selesai_baru: jam_selesai_baru ?? this.jam_selesai_baru,
      tanggal_perpanjangan: tanggal_perpanjangan ?? this.tanggal_perpanjangan,
      status: status ?? this.status,
    );
  }
}