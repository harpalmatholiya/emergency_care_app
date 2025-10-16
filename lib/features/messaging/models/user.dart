import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

part 'user.g.dart';

@HiveType(typeId: 2)
enum UserRole {
  @HiveField(0)
  nurse,
  @HiveField(1)
  doctor,
}

@HiveType(typeId: 3)
class User extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final UserRole role;

  @HiveField(3)
  final String email;

  @HiveField(4)
  final DateTime createdAt;

  @HiveField(5)
  final bool isActive;

  User({
    required this.id,
    required this.name,
    required this.role,
    required this.email,
    required this.createdAt,
    this.isActive = true,
  });

  factory User.create({
    required String name,
    required UserRole role,
    required String email,
  }) {
    return User(
      id: const Uuid().v4(),
      name: name,
      role: role,
      email: email,
      createdAt: DateTime.now(),
    );
  }

  User copyWith({
    String? id,
    String? name,
    UserRole? role,
    String? email,
    DateTime? createdAt,
    bool? isActive,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      role: role ?? this.role,
      email: email ?? this.email,
      createdAt: createdAt ?? this.createdAt,
      isActive: isActive ?? this.isActive,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'role': role.name,
      'email': email,
      'createdAt': createdAt.toIso8601String(),
      'isActive': isActive,
    };
  }

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      name: json['name'],
      role: UserRole.values.firstWhere(
        (e) => e.name == json['role'],
      ),
      email: json['email'],
      createdAt: DateTime.parse(json['createdAt']),
      isActive: json['isActive'] ?? true,
    );
  }
}

extension UserRoleExtension on UserRole {
  String get displayName {
    switch (this) {
      case UserRole.nurse:
        return 'Nurse';
      case UserRole.doctor:
        return 'Doctor';
    }
  }
}
