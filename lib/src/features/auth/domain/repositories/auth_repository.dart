import 'package:kidia/src/features/auth/domain/entities/user.dart';

abstract class AuthRepository {
  Future<void> signInWithEmail(String email);
  Future<void> signOut();
  Future<User?> getCurrentUser();
}
