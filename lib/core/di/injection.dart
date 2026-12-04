import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/auth/data/datasources/firebase_auth_datasource.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/get_current_user.dart';
import '../../features/auth/domain/usecases/sign_in_with_google.dart';
import '../../features/auth/domain/usecases/sign_out.dart';
import '../../features/auth/domain/usecases/watch_auth_state.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/export/data/services/csv_export_service.dart';
import '../../features/export/domain/usecases/export_feedback_csv.dart';
import '../../features/export/presentation/bloc/export_bloc.dart';
import '../../features/feedback/data/repositories/feedback_repository_impl.dart';
import '../../features/feedback/domain/repositories/feedback_repository.dart';
import '../../features/feedback/domain/usecases/get_all_feedbacks.dart';
import '../../features/feedback/domain/usecases/submit_feedback.dart';
import '../../features/feedback/presentation/bloc/feedback_flow_bloc.dart';
import '../database/app_database.dart';
import '../database/database_service.dart';
import '../device/device_info_service.dart';
import '../storage/media_storage_service.dart';

/// Global service locator instance.
final GetIt getIt = GetIt.instance;

/// Registers all core services, data sources, repositories, use cases, and BLoCs.
Future<void> configureDependencies() async {
  // External singletons
  final prefs = await SharedPreferences.getInstance();
  getIt
    ..registerSingleton<SharedPreferences>(prefs)
    ..registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance)
    ..registerLazySingleton<GoogleSignIn>(() => GoogleSignIn.instance)
    // Auth feature
    ..registerLazySingleton<FirebaseAuthDataSource>(
      () => FirebaseAuthDataSource(
        firebaseAuth: getIt<FirebaseAuth>(),
        googleSignIn: getIt<GoogleSignIn>(),
      ),
    )
    ..registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(getIt<FirebaseAuthDataSource>()),
    )
    ..registerLazySingleton<SignInWithGoogle>(
      () => SignInWithGoogle(getIt<AuthRepository>()),
    )
    ..registerLazySingleton<SignOut>(() => SignOut(getIt<AuthRepository>()))
    ..registerLazySingleton<WatchAuthState>(
      () => WatchAuthState(getIt<AuthRepository>()),
    )
    ..registerLazySingleton<GetCurrentUser>(
      () => GetCurrentUser(getIt<AuthRepository>()),
    )
    ..registerLazySingleton<AuthBloc>(
      () => AuthBloc(
        signInWithGoogle: getIt<SignInWithGoogle>(),
        signOut: getIt<SignOut>(),
        watchAuthState: getIt<WatchAuthState>(),
        getCurrentUser: getIt<GetCurrentUser>(),
      ),
    )
    // Database
    ..registerLazySingleton<AppDatabase>(AppDatabase.new)
    ..registerLazySingleton<DatabaseService>(
      () => DriftDatabaseService(getIt<AppDatabase>()),
    )
    // Feedback feature
    ..registerLazySingleton<FeedbackRepository>(
      () => FeedbackRepositoryImpl(getIt<DatabaseService>()),
    )
    ..registerLazySingleton<SubmitFeedback>(
      () => SubmitFeedback(getIt<FeedbackRepository>()),
    )
    ..registerLazySingleton<GetAllFeedbacks>(
      () => GetAllFeedbacks(getIt<FeedbackRepository>()),
    )
    ..registerLazySingleton<MediaStorageService>(MediaStoreStorageService.new)
    ..registerFactory<FeedbackFlowBloc>(
      () => FeedbackFlowBloc(
        submitFeedback: getIt<SubmitFeedback>(),
        mediaStorage: getIt<MediaStorageService>(),
      ),
    )
    // Export feature
    ..registerLazySingleton<DeviceInfoService>(DeviceInfoPlusService.new)
    ..registerLazySingleton<CsvExportService>(
      () => CsvExportService(getIt<DeviceInfoService>()),
    )
    ..registerLazySingleton<ExportFeedbackCsv>(
      () => ExportFeedbackCsv(
        feedbackRepository: getIt<FeedbackRepository>(),
        csvExportService: getIt<CsvExportService>(),
        mediaStorageService: getIt<MediaStorageService>(),
        authRepository: getIt<AuthRepository>(),
      ),
    )
    ..registerFactory<ExportBloc>(
      () => ExportBloc(exportFeedbackCsv: getIt<ExportFeedbackCsv>()),
    );
}
