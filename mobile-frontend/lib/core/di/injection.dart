import 'package:get_it/get_it.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../network/api_client.dart';
import '../network/socket_service.dart';
import '../locale/locale_controller.dart';
import '../../features/auth/repositories/auth_repository.dart';
import '../../features/auth/bloc/auth_bloc.dart';
import '../../features/claims/repositories/claims_repository.dart';
import '../../features/claims/bloc/claims_list_cubit.dart';
import '../../features/claims/bloc/claim_detail_cubit.dart';
import '../../features/claims/bloc/submit_claim_cubit.dart';
import '../../features/notifications/repositories/notifications_repository.dart';
import '../../features/notifications/bloc/notifications_cubit.dart';
import '../../features/users/repositories/users_repository.dart';
import '../../features/users/bloc/profile_cubit.dart';
import '../../features/chatbot/repositories/chatbot_repository.dart';
import '../../features/chatbot/bloc/chatbot_cubit.dart';
import '../../features/messaging/repositories/messaging_repository.dart';
import '../../features/messaging/bloc/messaging_cubit.dart';
import '../../features/home/bloc/home_cubit.dart';

final getIt = GetIt.instance;

void setupDependencyInjection() {
  // Core
  getIt.registerLazySingleton<FlutterSecureStorage>(
    () => const FlutterSecureStorage(),
  );

  getIt.registerLazySingleton<ApiClient>(
    () => ApiClient(
      baseUrl: const String.fromEnvironment(
        'API_BASE_URL',
        defaultValue: 'http://10.0.2.2:3003/api',
      ),
      storage: getIt<FlutterSecureStorage>(),
    ),
  );

  getIt.registerLazySingleton<SocketService>(
    () => SocketService(storage: getIt<FlutterSecureStorage>()),
  );

  getIt.registerLazySingleton<LocaleController>(
    () => LocaleController(storage: getIt<FlutterSecureStorage>()),
  );

  // Repositories
  getIt.registerLazySingleton<AuthRepository>(
    () => AuthRepository(getIt<ApiClient>()),
  );

  getIt.registerLazySingleton<ClaimsRepository>(
    () => ClaimsRepository(getIt<ApiClient>()),
  );

  getIt.registerLazySingleton<NotificationsRepository>(
    () => NotificationsRepository(getIt<ApiClient>()),
  );

  getIt.registerLazySingleton<UsersRepository>(
    () => UsersRepository(getIt<ApiClient>()),
  );

  getIt.registerLazySingleton<ChatbotRepository>(
    () => ChatbotRepository(getIt<ApiClient>()),
  );

  getIt.registerLazySingleton<MessagingRepository>(
    () => MessagingRepository(getIt<ApiClient>()),
  );

  // BLoCs / Cubits (factories - new instance each time a screen requests one)
  getIt.registerFactory<AuthBloc>(
    () => AuthBloc(getIt<AuthRepository>(), getIt<SocketService>()),
  );

  getIt.registerFactory<ClaimsListCubit>(
    () => ClaimsListCubit(getIt<ClaimsRepository>(), getIt<SocketService>()),
  );

  getIt.registerFactory<ClaimDetailCubit>(
    () => ClaimDetailCubit(getIt<ClaimsRepository>(), getIt<SocketService>()),
  );

  getIt.registerFactory<SubmitClaimCubit>(
    () => SubmitClaimCubit(getIt<ClaimsRepository>()),
  );

  getIt.registerFactory<ChatbotCubit>(
    () => ChatbotCubit(getIt<ChatbotRepository>(), getIt<SocketService>()),
  );

  getIt.registerFactory<MessagingCubit>(
    () => MessagingCubit(getIt<MessagingRepository>(), getIt<SocketService>()),
  );

  getIt.registerFactory<NotificationsCubit>(
    () => NotificationsCubit(getIt<NotificationsRepository>(), getIt<SocketService>()),
  );

  getIt.registerFactory<ProfileCubit>(
    () => ProfileCubit(getIt<UsersRepository>(), getIt<LocaleController>()),
  );

  getIt.registerFactory<HomeCubit>(
    () => HomeCubit(getIt<AuthRepository>(), getIt<ClaimsRepository>(), getIt<SocketService>()),
  );
}
