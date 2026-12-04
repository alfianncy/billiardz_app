class Membership {
  final String id;
  final int user_id;
  final String level;
  final int poin;
  final int diskon_persen;
  final DateTime tanggal_berakhir;

  Membership({
    required this.id,
    required this.user_id,
    required this.level,
    required this.poin,
    required this.diskon_persen,
    required this.tanggal_berakhir,
  });

  static int _parseInt(dynamic value, {int fallback = 0}) {
    if (value == null) return fallback;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString()) ?? fallback;
  }

  static DateTime _parseDateTime(dynamic value) {
    if (value == null) return DateTime.now();
    if (value is DateTime) return value;
    return DateTime.tryParse(value.toString()) ?? DateTime.now();
  }

  factory Membership.fromMap(Map<String, dynamic> map) {
    return Membership(
      id: map['id']?.toString() ?? '',
      user_id: _parseInt(map['user_id']),
      level: map['level']?.toString() ?? 'Regular',
      poin: _parseInt(map['poin']),
      diskon_persen: _parseInt(map['diskon_persen']),
      tanggal_berakhir: _parseDateTime(map['tanggal_berakhir']),
    );
  }

  factory Membership.fromJson(Map<String, dynamic> json) =>
      Membership.fromMap(json);

  Map<String, dynamic> toMap() => {
        'id': id,
        'user_id': user_id,
        'level': level,
        'poin': poin,
        'diskon_persen': diskon_persen,
        'tanggal_berakhir': tanggal_berakhir.toIso8601String(),
      };

  Map<String, dynamic> toJson() => toMap();
}