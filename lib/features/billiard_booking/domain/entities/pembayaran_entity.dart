class Payment {
  final int? id;
  final int reservasi_id;
  final String metode_bayar;
  final int jumlah_bayar;
  final DateTime tanggal_bayar;
  final String status_bayar;

  const Payment({
    this.id,
    required this.reservasi_id,
    required this.metode_bayar,
    required this.jumlah_bayar,
    required this.tanggal_bayar,
    required this.status_bayar,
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

  static DateTime _parseDateTime(dynamic value) {
    if (value == null) return DateTime.now();
    if (value is DateTime) return value;
    return DateTime.tryParse(value.toString()) ?? DateTime.now();
  }

  factory Payment.fromMap(Map<String, dynamic> map) {
    return Payment(
      id: _parseNullableInt(map['id']),
      reservasi_id: _parseInt(map['reservasi_id'] ?? map['orderId']),
      metode_bayar: (map['metode_bayar'] ?? map['method'] ?? '').toString(),
      jumlah_bayar: _parseInt(map['jumlah_bayar'] ?? map['amount']),
      tanggal_bayar: _parseDateTime(map['tanggal_bayar'] ?? map['paymentDate']),
      status_bayar: (map['status_bayar'] ?? map['status'] ?? '').toString(),
    );
  }

  factory Payment.fromJson(Map<String, dynamic> json) => Payment.fromMap(json);

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'reservasi_id': reservasi_id,
        'metode_bayar': metode_bayar,
        'jumlah_bayar': jumlah_bayar,
        'tanggal_bayar': tanggal_bayar.toIso8601String(),
        'status_bayar': status_bayar,
      };

  Map<String, dynamic> toJson() => toMap();

  Payment copyWith({
    int? id,
    int? reservasi_id,
    String? metode_bayar,
    int? jumlah_bayar,
    DateTime? tanggal_bayar,
    String? status_bayar,
  }) {
    return Payment(
      id: id ?? this.id,
      reservasi_id: reservasi_id ?? this.reservasi_id,
      metode_bayar: metode_bayar ?? this.metode_bayar,
      jumlah_bayar: jumlah_bayar ?? this.jumlah_bayar,
      tanggal_bayar: tanggal_bayar ?? this.tanggal_bayar,
      status_bayar: status_bayar ?? this.status_bayar,
    );
  }
}