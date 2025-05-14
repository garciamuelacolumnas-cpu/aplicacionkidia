import '../../domain/entities/activity.dart';

abstract class CommunicationProgressRepository {
  Future<void> addActivity(String userId, Activity activity);
}
