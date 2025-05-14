import 'dart:convert';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../domain/repositories/communication_progress_repository.dart';
import '../../domain/entities/activity.dart';

class SupabaseCommunicationProgressRepository
    implements CommunicationProgressRepository {
  final SupabaseClient _client;
  SupabaseCommunicationProgressRepository(this._client);

  @override
  Future<void> addActivity(String userId, Activity activity) async {
    // Mismo patrón de actividades: leer, concatenar y actualizar
    final resp = await _client
        .from('user_progress_profiles')
        .select('activities')
        .eq('id', userId)
        .single();

    Map<String, dynamic>? map = resp as Map<String, dynamic>?;
    List<dynamic> current = [];
    if (map != null && map.containsKey('activities')) {
      final v = map['activities'];
      if (v is String) {
        current = jsonDecode(v);
      } else if (v is List) {
        current = v;
      }
    }

    final updated = [
      ...current,
      {
        'area': 'Comunicación',
        'score': activity.score,
        'timestamp': activity.timestamp
      }
    ];

    await _client
        .from('user_progress_profiles')
        .update({'activities': updated}).eq('id', userId);
  }
}
