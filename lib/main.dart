import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:transportation/app.dart';
import 'core/utils/local_storage/storage_helper.dart';
import 'core/constants/app_colors.dart';
import 'core/services/api/endpoints.dart';
import 'core/utils/crypto/app_secrets.dart';
import 'firebase_options.dart';
import 'core/services/notification/push_notification_service.dart';
import 'routes/app_routes.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Load saved base URL
  final savedBaseUrl = await StorageHelper.getBaseUrl();
  if (savedBaseUrl != null) {
    Endpoints.baseUrl = savedBaseUrl;
  }

  // Load saved language & pre-hydrate cached backend uiLabels before first frame
  final langCode = await StorageHelper.getLanguage();
  Locale? initialLocale;
  Map<String, String> initialCachedLabels = const {};
  if (langCode != null) {
    final parts = langCode.split('_');
    if (parts.length == 2) {
      initialLocale = Locale(parts[0], parts[1]);
    } else if (parts.length == 1) {
      initialLocale = Locale(parts[0]);
    }
    initialCachedLabels = await StorageHelper.getLocalizedUiLabels(langCode);
  }

  // Load saved theme
  final themeStr = await StorageHelper.getThemeMode();
  ThemeMode initialThemeMode = ThemeMode.system;
  if (themeStr == 'light') initialThemeMode = ThemeMode.light;
  if (themeStr == 'dark') initialThemeMode = ThemeMode.dark;

  // Load saved primary color
  final primaryColorValue = await StorageHelper.getPrimaryColor();
  if (primaryColorValue != null) {
    AppColors.primary = Color(primaryColorValue);
  }

  // Load saved font size
  final fontSizeMultiplier = await StorageHelper.getFontSize();

  // Resolve initial route directly while native OS splash screen is visible
  final isIntroSeen = await StorageHelper.isIntroSeen();
  String initialRoute = AppRoutes.auth;
  if (!isIntroSeen) {
    initialRoute = AppRoutes.languageTheme;
  } else {
    final isLoggedIn = await StorageHelper.getLoginStatus();
    if (isLoggedIn) {
      final token = await StorageHelper.getToken();
      final exp = await StorageHelper.getTokenExpiry();
      final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      if (token == null || token.isEmpty || exp == null || now >= exp) {
        await StorageHelper.clearUserData();
      }
    }
  }

  await AppSecrets.load();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await PushNotificationService.instance.init();

  runApp(
    MyApp(
      initialLocale: initialLocale,
      initialCachedLabels: initialCachedLabels,
      initialThemeMode: initialThemeMode,
      initialFontSizeMultiplier: fontSizeMultiplier,
      initialRoute: initialRoute,
    ),
  );
}
