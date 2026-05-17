class AppUser {
  const AppUser({
    this.id,
    required this.name,
    required this.email,
    required this.password,
    required this.role,
  });

  final int? id;
  final String name;
  final String email;
  final String password;
  final String role;

  AppUser copyWith({
    int? id,
    String? name,
    String? email,
    String? password,
    String? role,
  }) {
    return AppUser(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      password: password ?? this.password,
      role: role ?? this.role,
    );
  }

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: _readInt(json, ['id', 'userId', 'userID']),
      name: _readString(json, ['name', 'fullName', 'userName', 'username']),
      email: _readString(json, ['email', 'emailAddress']),
      password: _readString(json, ['password']),
      role: _readString(json, ['role', 'roleName']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'email': email,
      'password': password,
      'role': role,
    };
  }

  static int? _readInt(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      final value = json[key];
      if (value is int) {
        return value;
      }
      if (value is String) {
        return int.tryParse(value);
      }
    }
    return null;
  }

  static String _readString(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      final value = json[key];
      if (value != null) {
        return value.toString();
      }
    }
    return '';
  }
}
