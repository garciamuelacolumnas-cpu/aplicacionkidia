import 'package:supabase_flutter/supabase_flutter.dart' as sp;
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';
import '../models/user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  final sp.SupabaseClient _client = sp.Supabase.instance.client;
  final AuthRemoteDataSource remoteDataSource;

  AuthRepositoryImpl({required this.remoteDataSource});

  @override
  Future<void> signInWithEmail(
    String email, {
    bool isSpecialist = false,
  }) {
    final redirect = isSpecialist
        ? 'io.supabase.kidia://login-callback-specialist'
        : 'io.supabase.kidia://login-callback';

    return _client.auth.signInWithOtp(
      email: email,
      emailRedirectTo: redirect,
      shouldCreateUser: !isSpecialist,
    );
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
