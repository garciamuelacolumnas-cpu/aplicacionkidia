import '../entities/communication_question.dart';
import '../../data/services/ai_communication_service.dart';

class GenerateCommunicationQuestionUseCase {
  final AICommunicationService _service;

  GenerateCommunicationQuestionUseCase(this._service);

  Future<List<CommunicationQuestion>> call() {
    return _service.generateQuestions();
  }
}
