import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'l10n/app_localizations.dart'; // <-- correct
import 'i18n/language_controller.dart'; // <-- locale controller

import 'screens/auth/signin_screen.dart' as signin;
import 'screens/auth/signup_screen.dart' as signup;
import 'screens/auth/forgot_password_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/dashboard/dashboard_screen.dart';
import 'screens/alerts/alerts_screen.dart';
import 'screens/profile/profile_screen.dart';
import 'screens/profile/update_profile_screen.dart';
import 'screens/profile/help_support_screen.dart';
import 'screens/settings/settings_screen.dart';
import 'screens/history/history_screen.dart';
import 'screens/map/map_screen.dart';
import 'screens/policy/privacy_policy_screen.dart';
import 'screens/settings/notifications_screen.dart';
import 'screens/settings/language_screen.dart';
import 'screens/admin/admin_dashboard_screen.dart';
import 'screens/admin/train_management_screen.dart';
import 'screens/admin/user_management_screen.dart';
import 'screens/admin/alert_control_screen.dart';
import 'screens/admin/system_settings_screen.dart'; // ✅ Added
import 'screens/admin/report_logs_screen.dart';      // ✅ Added
import 'screens/auth/role_selector_screen.dart';

// ✅ Add your new Train Situation screen import
import 'screens/train/train_situation_screen.dart';

import 'constants/app_colors.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final lang = await LanguageController.init(); // <-- load & set static instance
  runApp(MyApp(lang));
}

class MyApp extends StatelessWidget {
  final LanguageController lang;
  const MyApp(this.lang, {super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: lang, // rebuild MaterialApp when locale changes
      builder: (context, _) {
        return MaterialApp(
          title: 'SNCFT Train App',
          debugShowCheckedModeBanner: false,
          locale: lang.locale, // <-- apply current locale
          theme: ThemeData(
            fontFamily: 'Poppins',
            scaffoldBackgroundColor: AppColors.background,
            primaryColor: AppColors.primary,
            textTheme: const TextTheme(
              bodyMedium: TextStyle(color: Colors.black87),
            ),
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),

          // ✅ Localization configuration
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [
            Locale('en'),
            Locale('fr'),
            Locale('ar'),
            Locale('it'),
            Locale('de'),
            Locale('es'),
          ],

          initialRoute: '/select-role',

          routes: {
            '/': (context) => const signin.SigninScreen(),
            '/signin': (context) => const signin.SigninScreen(),
            '/signup': (context) => const signup.SignupScreen(),
            '/forgot': (context) => const ForgotPasswordScreen(),
            '/home': (context) => const HomeScreen(),
            '/dashboard': (context) => const DashboardScreen(),
            '/alerts': (context) => const AlertsScreen(),
            '/profile': (context) => const ProfileScreen(),
            '/update-profile': (context) => const UpdateProfileScreen(),
            '/settings': (context) => const SettingsScreen(),
            '/history': (context) => const HistoryScreen(),
            '/map': (context) => const MapScreen(),
            '/policy': (context) => const PrivacyPolicyScreen(),
            '/help': (context) => const HelpSupportScreen(),
            '/notifications': (context) => const NotificationsScreen(),
            '/language': (context) => const LanguageScreen(),
            '/admin-dashboard': (context) => const AdminDashboardScreen(),
            '/admin/trains': (context) => const TrainManagementScreen(),
            '/admin-users': (context) => const UserManagementScreen(),
            '/admin-alerts': (context) => const AlertControlScreen(),
            '/admin-settings': (context) => const SystemSettingsScreen(), // ✅
            '/admin-logs': (context) => const ReportLogsScreen(),         // ✅
            '/select-role': (context) => const RoleSelectorScreen(),

            '/admin': (_) => const AdminDashboardScreen(),
            '/admin/trains': (_) => const TrainManagementScreen(),
            '/admin-logs': (_) => const ReportLogsScreen(),
            '/admin-settings': (_) => const SystemSettingsScreen(),

            // ✅ Add your Train Situation route
            '/train-situation': (context) => const TrainSituationScreen(),
          },
        );
      },
    );
  }
}
