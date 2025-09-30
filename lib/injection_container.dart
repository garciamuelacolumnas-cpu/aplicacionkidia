import 'package:get_it/get_it.dart';
import 'package:kidia/src/core/services/connectivity_service.dart';
import 'package:kidia/src/features/communication/data/repositories/supabase_communication_progress_repository.dart';
import 'package:kidia/src/features/communication/domain/repositories/communication_progress_repository.dart';
import 'package:kidia/src/features/comprehension/data/repositories/supabase_user_progress_repository.dart';
import 'package:kidia/src/features/comprehension/domain/repositories/user_progress_repository.dart';
import 'package:kidia/src/features/emotions/data/repositories/supabase_user_progress_repository.dart';
import 'package:kidia/src/features/emotions/data/services/ai_emotion_service.dart';
import 'package:kidia/src/features/emotions/domain/repositories/user_progress_repository.dart';
import 'package:kidia/src/features/emotions/domain/usecases/generate_emotion_question_use_case.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:kidia/src/core/services/tts_service.dart';
import 'src/features/auth/data/datasources/auth_remote_data_source.dart';
import 'src/features/auth/data/repositories/auth_repository_impl.dart';
import 'src/features/auth/domain/repositories/auth_repository.dart';
import 'src/features/auth/domain/usecases/get_current_user_use_case.dart';
import 'src/features/auth/domain/usecases/sign_in_use_case.dart';
import 'src/features/auth/domain/usecases/sign_out_use_case.dart';
import 'src/features/auth/presentation/providers/auth_provider.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // Services
  final supabaseClient = Supabase.instance.client;
  sl.registerLazySingleton<ConnectivityService>(() => ConnectivityService());

  // Data Sources
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSource(client: supabaseClient),
  );
  sl.registerLazySingleton<SupabaseClient>(() => supabaseClient);
  sl.registerLazySingleton<TtsService>(() => TtsService());

  // Repositories
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<EmotionsProgressRepository>(
    () => SupabaseEmotionsProgressRepository(sl<SupabaseClient>()),
  );
  sl.registerLazySingleton<CommunicationProgressRepository>(
    () => SupabaseCommunicationProgressRepository(sl<SupabaseClient>()),
  );
  // en init()
  sl.registerLazySingleton<ComprehensionProgressRepository>(
      () => SupabaseComprehensionProgressRepository(sl<SupabaseClient>()));

  // Use Cases
  sl.registerLazySingleton<SignInUseCase>(() => SignInUseCase(sl()));
  sl.registerLazySingleton<SignOutUseCase>(() => SignOutUseCase(sl()));
  sl.registerLazySingleton<GetCurrentUserUseCase>(
      () => GetCurrentUserUseCase(sl()));

  // Providers
  sl.registerFactory(
    () => AuthProvider(
      signInUseCase: sl(),
      signOutUseCase: sl(),
      getCurrentUserUseCase: sl(),
    ),
  );
}
