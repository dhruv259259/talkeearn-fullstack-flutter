import 'package:equatable/equatable.dart';

class UserEntity extends Equatable {
  final String id;
  final String name;
  final String email;
  final String role; // 'caller' | 'host'
  final String? avatarUrl;
  final bool isVerified;
  final DateTime createdAt;

  const UserEntity({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.avatarUrl,
    required this.isVerified,
    required this.createdAt,
  });

  bool get isCaller => role == 'caller';
  bool get isHost => role == 'host';

  @override
  List<Object?> get props =>
      [id, name, email, role, avatarUrl, isVerified, createdAt];
}
