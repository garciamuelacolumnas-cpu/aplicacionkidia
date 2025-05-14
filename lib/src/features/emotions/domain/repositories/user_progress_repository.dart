import 'package:kidia/src/features/emotions/domain/entities/activity.dart';

abstract class EmotionsProgressRepository {
  Future<List<Activity>> fetchActivities(String userId);
  Future<void> addActivity(String userId, Activity activity);
}
