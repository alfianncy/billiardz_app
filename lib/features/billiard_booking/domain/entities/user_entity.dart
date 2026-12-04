class UserModel {
  final int? id;
  final int id_users;
  final String nama_lengkap;
  final String email;
  final String no_hp;
  final String password;
  final String role;
  final String status;
  final String created_at;

  const UserModel({
    this.id,
    required this.id_users,
    required this.nama_lengkap,
    required this.email,
    required this.no_hp,
    this.password = '',
    this.role = 'member',
    this.status = 'active',
    this.created_at = '',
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

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: _parseNullableInt(map['id']),
      id_users: _parseInt(map['id_users'] ?? map['user_id'] ?? map['id']),
      nama_lengkap: (map['nama_lengkap'] ?? map['name'] ?? '').toString(),
      email: (map['email'] ?? '').toString(),
      no_hp: (map['no_hp'] ?? map['phone'] ?? '').toString(),
      password: (map['password'] ?? '').toString(),
      role: (map['role'] ?? 'member').toString(),
      status: (map['status'] ?? 'active').toString(),
      created_at: (map['created_at'] ?? '').toString(),
    );
  }

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      UserModel.fromMap(json);

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'id_users': id_users,
        'nama_lengkap': nama_lengkap,
        'email': email,
        'no_hp': no_hp,
        if (password.isNotEmpty) 'password': password,
        'role': role,
        'status': status,
        if (created_at.isNotEmpty) 'created_at': created_at,
      };

  Map<String, dynamic> toJson() => toMap();

  UserModel copyWith({
    int? id,
    int? id_users,
    String? nama_lengkap,
    String? email,
    String? no_hp,
    String? password,
    String? role,
    String? status,
    String? created_at,
  }) {
    return UserModel(
      id: id ?? this.id,
      id_users: id_users ?? this.id_users,
      nama_lengkap: nama_lengkap ?? this.nama_lengkap,
      email: email ?? this.email,
      no_hp: no_hp ?? this.no_hp,
      password: password ?? this.password,
      role: role ?? this.role,
      status: status ?? this.status,
      created_at: created_at ?? this.created_at,
    );
  }
}