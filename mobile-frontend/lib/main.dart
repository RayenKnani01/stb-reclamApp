import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'core/constants/app_routes.dart';
import 'core/constants/app_strings.dart';
import 'core/theme/app_theme.dart';
import 'core/di/injection.dart';
import 'core/locale/locale_controller.dart';
import 'l10n/generated/app_localizations.dart';
import 'features/auth/screens/login_screen.dart';
import 'features/auth/screens/register_screen.dart';
import 'features/auth/screens/otp_screen.dart';
import 'features/auth/screens/forgot_password_screen.dart';
import 'features/auth/screens/reset_password_screen.dart';
import 'features/home/screens/home_screen.dart';
import 'features/claims/screens/claims_list_screen.dart';
import 'features/claims/screens/claim_detail_screen.dart';
import 'features/claims/screens/submit_claim_screen.dart';
import 'features/chatbot/screens/chatbot_screen.dart';
import 'features/messaging/screens/messaging_screen.dart';
import 'features/notifications/screens/notifications_screen.dart';
import 'features/users/screens/profile_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('fr_FR');
  await initializeDateFormatting('en_US');
  setupDependencyInjection();
  await getIt<LocaleController>().loadCached();
  runApp(const StbReclamApp());
}

class StbReclamApp extends StatelessWidget {
  const StbReclamApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale>(
      valueListenable: getIt<LocaleController>(),
      builder: (context, locale, _) => MaterialApp(
        title: AppStrings.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        locale: locale,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        initialRoute: AppRoutes.login,
        routes: {
          AppRoutes.login: (_) => const LoginScreen(),
          AppRoutes.register: (_) => const RegisterScreen(),
          AppRoutes.otp: (_) => const OtpScreen(),
          AppRoutes.forgotPassword: (_) => const ForgotPasswordScreen(),
          AppRoutes.resetPassword: (_) => const ResetPasswordScreen(),
          AppRoutes.home: (_) => const HomeScreen(),
          AppRoutes.claimsList: (_) => const ClaimsListScreen(),
          AppRoutes.claimDetail: (_) => const ClaimDetailScreen(),
          AppRoutes.submitClaim: (_) => const SubmitClaimScreen(),
          AppRoutes.chatbot: (_) => const ChatbotScreen(),
          AppRoutes.messaging: (_) => const MessagingScreen(),
          AppRoutes.notifications: (_) => const NotificationsScreen(),
          AppRoutes.profile: (_) => const ProfileScreen(),
        },
      ),
    );
  }
}
