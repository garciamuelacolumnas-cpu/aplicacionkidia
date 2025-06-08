import 'package:kidia/src/features/auth/domain/entities/user.dart';

abstract class AuthRepository {
  /// Envía un magic link al email. Si isSpecialist==true, redirige al callback de especialista.
  Future<void> signInWithEmail(
    String email, {
    bool isSpecialist = false,
  });
  Future<void> signOut();
  Future<User?> getCurrentUser();
}
