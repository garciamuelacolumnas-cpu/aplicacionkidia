import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  final SupabaseClient _client = Supabase.instance.client;

  SupabaseClient get client => _client;

  Future<void> saveProfile(Map<String, dynamic> profileData) async {
    final response = await _client.from('profiles').upsert(profileData);
    if (response.error != null) {
      throw Exception('Error al guardar el perfil: ${response.error!.message}');
    }
  }
}
