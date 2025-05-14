import 'dart:convert';
import 'package:kidia/src/features/comprehension/domain/entities/activity.dart';
import 'package:kidia/src/features/comprehension/domain/repositories/user_progress_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseComprehensionProgressRepository
    implements ComprehensionProgressRepository {
  final SupabaseClient _db;
  SupabaseComprehensionProgressRepository(this._db);

  @override
  Future<List<Activity>> fetchActivities(String userId) async {
    final resp = await _db
        .from('user_progress_profiles')
        .select('activities')
        .eq('id', userId)
        .single();
    final raw = resp['activities'];
    if (raw is List) {
      return raw
          .map((e) => Activity(
                area: e['area'],
                score: (e['score'] as num).toDouble(),
                timestamp: e['timestamp'] as int,
              ))
          .toList();
    }
    return [];
  }

  @override
  Future<void> addActivity(String userId, Activity activity) async {
    final existing = await fetchActivities(userId);
    existing.add(activity);
    await _db.from('user_progress_profiles').update({
      'activities': existing.map((a) => a.toJson()).toList(),
    }).eq('id', userId);
  }
}
