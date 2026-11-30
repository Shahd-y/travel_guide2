import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'package:travel_guide/providers/auth_provider.dart';
import 'package:travel_guide/providers/favorites_provider.dart';
import 'package:travel_guide/providers/language_provider.dart';
import 'package:travel_guide/providers/notification_provider.dart';
import 'package:travel_guide/providers/reviews_provider.dart';
import 'package:travel_guide/providers/trip_provider.dart';
import 'package:travel_guide/providers/user_provider.dart';
import 'package:travel_guide/l10n/generated/app_localizations.dart';
import 'package:travel_guide/screens/LoginScreen.dart';
import 'package:travel_guide/screens/Profiles/ChangePasswordPage.dart';
import 'package:travel_guide/screens/Profiles/ContactSupportPage.dart';
import 'package:travel_guide/screens/Profiles/CurrencyPage.dart';
import 'package:travel_guide/screens/Profiles/DistanceUnitsPage.dart';
import 'package:travel_guide/screens/Profiles/HelpCenterPage.dart';
import 'package:travel_guide/screens/Profiles/LanguageSetting.dart';
import 'package:travel_guide/screens/Profiles/LogoutPage.dart';
import 'package:travel_guide/screens/Profiles/PrivacyPolicyPage.dart';
import 'package:travel_guide/screens/Profiles/TermsOfServicePage.dart';
import 'package:travel_guide/screens/Start.dart';
import 'package:travel_guide/Services/api_client.dart';
import 'package:travel_guide/Services/auth_service.dart';

final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final userProvider = UserProvider();
  final languageProvider = LanguageProvider();

  await userProvider.loadSavedImage();
  userProvider.loadNotificationSettings();
  await languageProvider.loadSavedLanguage();

  ApiClient.onUnauthorized = () async {
    final session = await AuthService.getSessionData();
    if ((session['token'] ?? '').isEmpty ||
        (session['account_type'] ?? 'user') != 'user') {
      return;
    }

    final context = appNavigatorKey.currentContext;
    if (context != null) {
      await context.read<AuthProvider>().expireUserSession();
      if (context.mounted) {
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          const SnackBar(
            content: Text('Your session expired. Please sign in again.'),
          ),
        );
      }
    } else {
      await AuthService.clearSession();
    }

    appNavigatorKey.currentState?.pushNamedAndRemoveUntil(
      '/login',
      (route) => false,
    );
  };

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => FavoritesProvider()),
        ChangeNotifierProvider(create: (_) => TripProvider()),
        ChangeNotifierProvider.value(value: userProvider),
        ChangeNotifierProvider.value(value: languageProvider),
        ChangeNotifierProvider(create: (_) => ReviewsProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  // Use the same global key to avoid duplicates during rebuilds
  final GlobalKey<NavigatorState> _navigatorKey = appNavigatorKey;

  @override
  Widget build(BuildContext context) {
    return Consumer<LanguageProvider>(
      builder: (context, languageProvider, _) {
        return MaterialApp(
          navigatorKey: _navigatorKey,
          debugShowCheckedModeBanner: false,
          locale: languageProvider.locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: const Start(),
          routes: {
            '/login': (context) => const LoginScreen(),
            '/logout': (context) => const LogoutPage(),
            '/Currency': (context) => const CurrencyPage(),
            '/Language': (context) => const LanguageSetting(),
            '/Distance Uints': (context) => const DistanceUnitsPage(),
            '/Change Password': (context) => const ChangePasswordPage(),
            '/Privacy Policy': (context) => const PrivacyPolicyPage(),
            '/Terms of Service': (context) => const TermsOfServicePage(),
            '/Help Center': (context) => const HelpCenterPage(),
            '/Contact Support': (context) => const ContactSupportPage(),
          },
        );
      },
    );
  }
}
