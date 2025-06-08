import '../repositories/auth_repository.dart';

class SignInUseCase {
  final AuthRepository repository;
  SignInUseCase(this.repository);

  Future<void> call(
    String email, {
    bool isSpecialist = false,
  }) {
    return repository.signInWithEmail(
      email,
      isSpecialist: isSpecialist,
    );
  }
}
