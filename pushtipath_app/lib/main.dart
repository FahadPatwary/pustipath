import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'package:pushtipath_app/core/router/app_router.dart';
import 'package:pushtipath_app/core/theme/app_theme.dart';
import 'package:pushtipath_app/firebase_options.dart';
import 'package:pushtipath_app/l10n/app_localizations.dart';
import 'package:pushtipath_app/services/academy_service.dart';
import 'package:pushtipath_app/services/firebase_auth_service.dart';
import 'package:pushtipath_app/services/phone_auth_service.dart';
import 'package:pushtipath_app/services/chat_service.dart';
import 'package:pushtipath_app/services/child_service.dart';
import 'package:pushtipath_app/services/community_service.dart';
import 'package:pushtipath_app/services/language_service.dart';
import 'package:pushtipath_app/services/local_notification_service.dart';
import 'package:pushtipath_app/services/notification_service.dart';
import 'package:pushtipath_app/services/offline_cache_service.dart';
import 'package:pushtipath_app/services/malnutrition_model_service.dart';
import 'package:pushtipath_app/services/face_screening_service.dart';
import 'package:pushtipath_app/services/scan_service.dart';
import 'package:pushtipath_app/services/tts_service.dart';
import 'package:pushtipath_app/services/location_service.dart';
import 'package:pushtipath_app/services/fcm_service.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

// ── Global chat FAB wiring ────────────────────────────────────────────────
final _navigatorKey = GlobalKey<NavigatorState>();
final _showChatFab = ValueNotifier<bool>(false);

// Routes where the floating chat button should NOT appear
const _noFabRoutes = {
  '/',
  '/language',
  '/onboarding1',
  '/onboarding2',
  '/onboarding3',
  '/login',
  '/login_simple',
  '/registration',
  '/registration_simple',
  '/otp_request',
  '/otp_verify',
  '/reset_password',
  '/profile_setup',
  '/ai_chatbot',
};

class _ChatFabObserver extends NavigatorObserver {
  // Defer the ValueNotifier write to post-frame to avoid
  // "setState called during build" which triggers Flutter's red error screen.
  void _check(String? name) {
    if (name == null) return; // skip unnamed/internal routes
    final show = !_noFabRoutes.contains(name);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showChatFab.value = show;
    });
  }

  @override
  void didPush(Route route, Route? previousRoute) =>
      _check(route.settings.name);
  @override
  void didPop(Route route, Route? previousRoute) =>
      _check(previousRoute?.settings.name);
  @override
  void didReplace({Route? newRoute, Route? oldRoute}) =>
      _check(newRoute?.settings.name);
  @override
  void didRemove(Route route, Route? previousRoute) =>
      _check(previousRoute?.settings.name);
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  ErrorWidget.builder = (FlutterErrorDetails details) => const SizedBox.shrink();

  // Firebase is the primary backend (auth + Firestore).
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Register background FCM handler before any other FCM usage.
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  await OfflineCacheService.initHive();
  await LocalNotificationService().initialize();

  final languageService = LanguageService();
  await languageService.loadSavedLanguage();

  // Create cache service first so it can be passed to auth (for cache-clearing
  // on logout) and to ChildService (for offline write-queue).
  final offlineCacheService = OfflineCacheService();

  final authService = FirebaseAuthService();
  authService.setCacheService(offlineCacheService);
  await authService.initialize();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: languageService),
        ChangeNotifierProvider.value(value: authService),
        ChangeNotifierProvider(create: (_) => PhoneAuthService()),
        ChangeNotifierProvider.value(value: offlineCacheService),
        ChangeNotifierProvider(create: (_) => ChildService(cache: offlineCacheService)),
        ChangeNotifierProvider(create: (_) => ScanService()),
        ChangeNotifierProvider(create: (_) => MalnutritionModelService()),
        ChangeNotifierProvider(create: (_) => FaceScreeningService()),
        ChangeNotifierProvider(create: (_) => AcademyService()),
        ChangeNotifierProvider(create: (_) => CommunityService()),
        ChangeNotifierProvider(create: (_) => NotificationService()),
        ChangeNotifierProvider(create: (_) => TtsService()),
        ChangeNotifierProvider(create: (_) => LocationService()),
        ChangeNotifierProvider(create: (_) => ChatService()),
      ],
      child: const PushtiPathApp(),
    ),
  );
}

class PushtiPathApp extends StatelessWidget {
  const PushtiPathApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<LanguageService>(
      builder: (context, languageService, _) {
        return MaterialApp(
          title: 'PushtiPath',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          locale: languageService.currentLocale,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          initialRoute: AppRouter.splash,
          routes: AppRouter.routes,
          navigatorKey: _navigatorKey,
          navigatorObservers: [_ChatFabObserver()],
          // builder: (context, child) {
          //   return Stack(
          //     children: [
          //       // Navigator tree fills all available space
          //       Positioned.fill(child: child!),

          //       // Chat FAB — rendered above every screen via the root Stack
          //       ValueListenableBuilder<bool>(
          //         valueListenable: _showChatFab,
          //         builder: (_, show, __) => show
          //             ? Positioned(
          //                 bottom: 88,
          //                 right: 16,
          //                 child: FloatingActionButton(
          //                   heroTag: 'global_chat_fab',
          //                   onPressed: () => _navigatorKey.currentState
          //                       ?.pushNamed('/ai_chatbot'),
          //                   backgroundColor: AppColors.primary,
          //                   tooltip: 'PushtiPath AI',
          //                   child: const Icon(Icons.smart_toy,
          //                       color: Colors.white),
          //                 ),
          //               )
          //             : const SizedBox.shrink(),
          //       ),
          //     ],
          //   );
          // },
        );
      },
    );
  }
}
