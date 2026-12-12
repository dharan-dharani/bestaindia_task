class UserModel {
  final String uid;
  final String email;
  final String password;
  final String role;
  final String name;

  UserModel({
    required this.uid,
    required this.email,
    required this.password,
    required this.role,
    required this.name,
  });

  factory UserModel.fromMap(Map<String, dynamic> map, String uid) {
    return UserModel(
      uid: uid,
      email: map['email'] ?? '',
      password: map['password'] ?? '',
      role: map['role'] ?? '',
      name: map['name'] ?? '',
    );
  }

  UserModel copyWith({
    String? uid,
    String? email,
    String? password,
    String? role,
    String? name,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      password: password ?? this.password,
      role: role ?? this.role,
      name: name ?? this.name,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'password': password,
      'role': role,
      'name': name,
    };
  }
}
