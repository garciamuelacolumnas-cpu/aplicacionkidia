import 'package:kidia/src/features/comprehension/domain/entities/activity.dart';

abstract class ComprehensionProgressRepository {
  Future<List<Activity>> fetchActivities(String userId);
  Future<void> addActivity(String userId, Activity activity);
}
