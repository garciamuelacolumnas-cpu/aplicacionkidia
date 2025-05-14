import '../entities/emotion_question.dart';
import '../../data/services/ai_emotion_service.dart';

class GenerateEmotionQuestionUseCase {
  final AIEmotionService _service;
  GenerateEmotionQuestionUseCase(this._service);

  Future<EmotionQuestion> call() => _service.generateQuestion();
}
