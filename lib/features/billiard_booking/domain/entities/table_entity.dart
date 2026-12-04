class Meja {
  final int? id;
  final String no_meja;
  final String tipe_meja;
  final int harga_per_jam;
  final String status;

  const Meja({
    this.id,
    required this.no_meja,
    required this.tipe_meja,
    required this.harga_per_jam,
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

  factory Meja.fromMap(Map<String, dynamic> map) {
    return Meja(
      id: _parseNullableInt(map['id']),
      no_meja: (map['no_meja'] ?? map['table_name'] ?? '').toString(),
      tipe_meja: (map['tipe_meja'] ?? map['category'] ?? 'Standard').toString(),
      harga_per_jam: _parseInt(map['harga_per_jam'] ?? map['price']),
      status: (map['status'] ?? 'tersedia').toString(),
    );
  }

  factory Meja.fromJson(Map<String, dynamic> json) => Meja.fromMap(json);

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'no_meja': no_meja,
        'tipe_meja': tipe_meja,
        'harga_per_jam': harga_per_jam,
        'status': status,
      };

  Map<String, dynamic> toJson() => toMap();

  Meja copyWith({
    int? id,
    String? no_meja,
    String? tipe_meja,
    int? harga_per_jam,
    String? status,
  }) {
    return Meja(
      id: id ?? this.id,
      no_meja: no_meja ?? this.no_meja,
      tipe_meja: tipe_meja ?? this.tipe_meja,
      harga_per_jam: harga_per_jam ?? this.harga_per_jam,
      status: status ?? this.status,
    );
  }
}