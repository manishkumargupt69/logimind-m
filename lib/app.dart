import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'core/theme/app_theme.dart';
import 'routes/app_pages.dart';
import 'core/localization/app_translations.dart';
import 'core/bindings/initial_binding.dart';
import 'core/widgets/banners/location_warning_banner.dart';

class MyApp extends StatelessWidget {
  final Locale? initialLocale;
  final Map<String, String> initialCachedLabels;
  final ThemeMode initialThemeMode;
  final double initialFontSizeMultiplier;
  final String? initialRoute;

  const MyApp({
    super.key,
    this.initialLocale,
    this.initialCachedLabels = const {},
    this.initialThemeMode = ThemeMode.system,
    this.initialFontSizeMultiplier = 1.0,
    this.initialRoute,
  });

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Jivonex',
      theme: AppTheme.lightTheme(fontSizeMultiplier: initialFontSizeMultiplier),
      darkTheme: AppTheme.darkTheme(
        fontSizeMultiplier: initialFontSizeMultiplier,
      ),
      themeMode: initialThemeMode,
      initialBinding: InitialBinding(),
      initialRoute: initialRoute ?? AppPages.initial,
      getPages: AppPages.routes,
      debugShowCheckedModeBanner: false,
      translations: AppTranslations(
        initialLangCode: initialLocale?.languageCode ?? 'en',
        initialCachedLabels: initialCachedLabels,
      ),
      locale: initialLocale ?? const Locale('en'),
      fallbackLocale: const Locale('en'),
      builder: (context, child) {
        final mediaQueryData = MediaQuery.of(context);

        // 1. Define the baseline layout width of the design (392 DP)
        const double designWidth = 392.0;
        final double screenWidth = mediaQueryData.size.width;

        // Calculate scaling factor if the phone's screen width is smaller than 392
        final double scale = screenWidth < designWidth ? (screenWidth / designWidth) : 1.0;

        // 2. Force text scaling to 1.0 AND override the size so the app lays out at 392 DP
        final customMediaQuery = mediaQueryData.copyWith(
          textScaler: TextScaler.noScaling,
          size: Size(designWidth, mediaQueryData.size.height / scale),
        );

        Widget appWidget = SafeArea(
          top: false,
          bottom: true,
          right: false,
          left: false,
          child: Column(
            children: [
              const LocationWarningBanner(),
              Expanded(child: child ?? const SizedBox.shrink()),
            ],
          ),
        );

        // 3. Scale down using FittedBox to fit the screen and ensure touch events are mapped perfectly
        if (scale < 1.0) {
          appWidget = FittedBox(
            fit: BoxFit.contain,
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: designWidth,
              height: mediaQueryData.size.height / scale,
              child: appWidget,
            ),
          );
        }

        return MediaQuery(
          data: customMediaQuery,
          child: appWidget,
        );
      },
    );
  }
}
