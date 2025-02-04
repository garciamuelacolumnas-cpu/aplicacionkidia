import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthRemoteDataSource {
  final SupabaseClient client;

  AuthRemoteDataSource({required this.client});

  Future<void> signInWithEmail(String email) async {
    await client.auth.signInWithOtp(
      email: email,
      emailRedirectTo:
          kIsWeb ? null : 'io.supabase.flutterquickstart://login-callback/',
    );
  }

  Future<void> signOut() async {
    await client.auth.signOut();
  }

  User? getCurrentUser() {
    final session = client.auth.currentSession;
    return session?.user;
  }
}
