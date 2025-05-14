import 'package:kidia/src/features/comprehension/domain/entities/comprehension_question.dart';
import '../../data/services/ai_comprehension_service.dart';

class GenerateEmotionQuestionUseCase {
  final AIComprehensionService _service;
  GenerateEmotionQuestionUseCase(this._service);

  Future<ComprehensionQuestion> call() => _service.generateQuestion();
}
