import 'dart:async';
import 'package:kidia/src/features/auth/data/models/user_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;
import 'package:flutter/material.dart';
import '../../domain/usecases/sign_in_use_case.dart';
import '../../domain/usecases/sign_out_use_case.dart';
import '../../domain/usecases/get_current_user_use_case.dart';
import '../../domain/entities/user.dart';

class AuthProvider extends ChangeNotifier {
  final SignInUseCase signInUseCase;
  final SignOutUseCase signOutUseCase;
  final GetCurrentUserUseCase getCurrentUserUseCase;
  late final StreamSubscription<supabase.AuthState> _authStateSubscription;

  AuthProvider({
    required this.signInUseCase,
    required this.signOutUseCase,
    required this.getCurrentUserUseCase,
  }) {
    _authStateSubscription = supabase
        .Supabase.instance.client.auth.onAuthStateChange
        .listen(_onAuthStateChange);
  }

  void _onAuthStateChange(supabase.AuthState data) {
    final event = data.event;
    final session = data.session;

    if (event == supabase.AuthChangeEvent.signedIn) {
      _currentUser = UserModel.fromSupabaseUser(session!.user);
      notifyListeners();
    } else if (event == supabase.AuthChangeEvent.signedOut) {
      _currentUser = null;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _authStateSubscription.cancel();
    super.dispose();
  }

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  User? _currentUser;
  User? get currentUser => _currentUser;

  Future<void> signIn(String email, {bool isSpecialist = false}) async {
    _isLoading = true;
    notifyListeners();

    try {
      await signInUseCase.call(
        email,
        isSpecialist: isSpecialist,
      );
    } catch (e) {
      print('Error $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signUpWithPassword(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      final res = await supabase.Supabase.instance.client.auth.signUp(
        email: email,
        password: password,
      );
      if (res.session == null) {
        // No se creó sesión, probablemente credenciales incorrectas.
        throw Exception("Credenciales incorrectas");
      }
      // Si se crea sesión al registrarse, el listener onAuthStateChange
      // ya actualizará _currentUser.
    } catch (e) {
      print("Error en signUp: $e");
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signInwithPassword(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      // Utiliza el método signInWithPassword de Supabase para autenticar.
      final response =
          await supabase.Supabase.instance.client.auth.signInWithPassword(
        email: email,
        password: password,
      );

      // Si la autenticación es exitosa, el listener de onAuthStateChange se encargará
      // de actualizar _currentUser.
      if (response.session == null) {
        // No se creó sesión, probablemente credenciales incorrectas.
        throw Exception("Credenciales incorrectas");
      }
    } catch (e) {
      print('Error en signIn: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> isUserRegistered() async {
    if (_currentUser == null) return false;

    final supabaseClient = supabase.Supabase.instance.client;

    try {
      final response = await supabaseClient
          .from('profiles')
          .select('register, username, userlastname')
          .eq('id', _currentUser!.id)
          .maybeSingle();

      if (response == null) return false;

      final isRegisterTrue = response['register'] == true;
      final hasName = (response['username'] ?? '').toString().isNotEmpty;
      final hasLastname =
          (response['userlastname'] ?? '').toString().isNotEmpty;

      return isRegisterTrue && hasName && hasLastname;
    } catch (e) {
      print('Error al validar el registro del usuario: $e');
      return false;
    }
  }

  Future<void> checkCurrentUser() async {
    _currentUser = await getCurrentUserUseCase.call();
    notifyListeners();
  }

  Future<void> signOut() async {
    await signOutUseCase.call();
    _currentUser = null;
    notifyListeners();
  }

  Future<void> completeRegistration(Map<String, dynamic> profileData) async {
    if (_currentUser == null) return;

    final supabaseClient = supabase.Supabase.instance.client;

    profileData['id'] = _currentUser!.id;
    profileData['register'] = true;
    await supabaseClient.from('profiles').upsert(profileData);
  }
}
