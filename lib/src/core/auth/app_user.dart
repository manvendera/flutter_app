import 'app_role.dart';

class AppUser {
  final String id;
  final String email;
  final String? name;
  final AppRole role;
  final bool isBlocked;

  const AppUser({
    required this.id,
    required this.email,
    required this.role,
    this.name,
    this.isBlocked = false,
  });
}

