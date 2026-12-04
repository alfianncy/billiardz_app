class Riwayat {
  final int? id;
  final int user_id;
  final int meja_id;
  final int reservasi_id;
  final String tanggal_main;
  final int durasi_jam;
  final int total_bayar;
  final String metode_bayar;
  final String status;

  const Riwayat({
    this.id,
    required this.user_id,
    required this.meja_id,
    required this.reservasi_id,
    required this.tanggal_main,
    required this.durasi_jam,
    required this.total_bayar,
    required this.metode_bayar,
    required this.status,
  });

  static int _parseInt(dynamic value, {int fallback = 0}) {
    if (value == null) return fallback;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString()) ?? fallback;
  }

  static int? _parseNullableInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString());
  }

  factory Riwayat.fromMap(Map<String, dynamic> map) {
    return Riwayat(
      id: _parseNullableInt(map['id']),
      user_id: _parseInt(map['user_id'] ?? map['userId']),
      meja_id: _parseInt(map['meja_id'] ?? map['table_id'] ?? map['mejaId']),
      reservasi_id:
          _parseInt(map['reservasi_id'] ?? map['booking_id'] ?? map['orderId']),
      tanggal_main:
          (map['tanggal_main'] ?? map['booking_date'] ?? '').toString(),
      durasi_jam: _parseInt(
        map['durasi_jam'] ?? map['duration_hours'],
        fallback: 1,
      ),
      total_bayar: _parseInt(
        map['total_bayar'] ?? map['total_harga'] ?? map['amount'],
      ),
      metode_bayar:
          (map['metode_bayar'] ?? map['method'] ?? '').toString(),
      status: (map['status'] ?? 'selesai').toString(),
    );
  }

  factory Riwayat.fromJson(Map<String, dynamic> json) => Riwayat.fromMap(json);

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'user_id': user_id,
        'meja_id': meja_id,
        'reservasi_id': reservasi_id,
        'tanggal_main': tanggal_main,
        'durasi_jam': durasi_jam,
        'total_bayar': total_bayar,
        'metode_bayar': metode_bayar,
        'status': status,
      };

  Map<String, dynamic> toJson() => toMap();

  Riwayat copyWith({
    int? id,
    int? user_id,
    int? meja_id,
    int? reservasi_id,
    String? tanggal_main,
    int? durasi_jam,
    int? total_bayar,
    String? metode_bayar,
    String? status,
  }) {
    return Riwayat(
      id: id ?? this.id,
      user_id: user_id ?? this.user_id,
      meja_id: meja_id ?? this.meja_id,
      reservasi_id: reservasi_id ?? this.reservasi_id,
      tanggal_main: tanggal_main ?? this.tanggal_main,
      durasi_jam: durasi_jam ?? this.durasi_jam,
      total_bayar: total_bayar ?? this.total_bayar,
      metode_bayar: metode_bayar ?? this.metode_bayar,
      status: status ?? this.status,
    );
  }
}