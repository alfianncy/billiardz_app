class BookingEntity {
  final int? id;
  final int user_id;
  final int meja_id;
  final String tanggal_main;
  final String jam_mulai;
  final int durasi_jam;
  final int total_harga;
  final String status;

  const BookingEntity({
    this.id,
    required this.user_id,
    required this.meja_id,
    required this.tanggal_main,
    this.jam_mulai = '',
    required this.durasi_jam,
    required this.total_harga,
    required this.status,
  });

  int get userId => user_id;
  int get tableId => meja_id;
  String get tableName => meja_id > 0 ? 'Meja #$meja_id' : 'Meja Billiard';
  String get bookingDate => tanggal_main;
  int get durationHours => durasi_jam;
  int get totalPrice => total_harga;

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

  factory BookingEntity.fromJson(Map<String, dynamic> json) {
    return BookingEntity(
      id: _parseNullableInt(json['id']),
      user_id: _parseInt(json['user_id'] ?? json['userId']),
      meja_id: _parseInt(json['meja_id'] ?? json['table_id'] ?? json['mejaId']),
      tanggal_main: (json['tanggal_main'] ??
              json['booking_date'] ??
              json['tanggalMain'] ??
              '')
          .toString(),
      jam_mulai: (json['jam_mulai'] ?? json['start_time'] ?? '').toString(),
      durasi_jam: _parseInt(
        json['durasi_jam'] ?? json['duration_hours'] ?? json['durasiJam'],
        fallback: 1,
      ),
      total_harga: _parseInt(
        json['total_harga'] ?? json['total_price'] ?? json['totalHarga'],
      ),
      status: (json['status'] ?? 'active').toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'user_id': user_id,
      'meja_id': meja_id,
      'tanggal_main': tanggal_main,
      'jam_mulai': jam_mulai,
      'durasi_jam': durasi_jam,
      'total_harga': total_harga,
      'status': status,
    };
  }

  Map<String, dynamic> toUpdateJson() {
    return {
      'durasi_jam': durasi_jam,
      'total_harga': total_harga,
      'status': status,
    };
  }

  BookingEntity copyWith({
    int? id,
    int? user_id,
    int? meja_id,
    String? tanggal_main,
    String? jam_mulai,
    int? durasi_jam,
    int? total_harga,
    String? status,
  }) {
    return BookingEntity(
      id: id ?? this.id,
      user_id: user_id ?? this.user_id,
      meja_id: meja_id ?? this.meja_id,
      tanggal_main: tanggal_main ?? this.tanggal_main,
      jam_mulai: jam_mulai ?? this.jam_mulai,
      durasi_jam: durasi_jam ?? this.durasi_jam,
      total_harga: total_harga ?? this.total_harga,
      status: status ?? this.status,
    );
  }
}