import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';
import '../models/user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;

  AuthRepositoryImpl({required this.remoteDataSource});

  @override
  Future<void> signInWithEmail(String email) async {
    await remoteDataSource.signInWithEmail(email);
  }

  @override
  Future<void> signOut() async {
    await remoteDataSource.signOut();
  }

  @override
  Future<User?> getCurrentUser() async {
    final supabaseUser = remoteDataSource.getCurrentUser();
    if (supabaseUser != null) {
      return UserModel.fromSupabaseUser(supabaseUser);
    }
    return null;
  }
}
