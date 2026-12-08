import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants/fonts.dart';
import '../core/platform/platform_utils.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';
import '../presentation/controllers/providers.dart';
import '../presentation/screens/app_shell.dart';

class MasbahatiApp extends ConsumerWidget {
  const MasbahatiApp({super.key});

  static const _delegates = [
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ];
  static const _locales = [Locale('ar'), Locale('en')];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider);
    final locale = Locale(s.locale);
    final font = fontFamilyOf(s.font);
    Widget applyFont(BuildContext c, Widget? child) => DefaultTextStyle.merge(
        style: TextStyle(fontFamily: font), child: child ?? const SizedBox());

    if (PlatformUtils.isIOS) {
      final b = s.themeMode == 'light'
          ? Brightness.light
          : s.themeMode == 'dark'
              ? Brightness.dark
              : null; // null = follow system
      return CupertinoApp(
        debugShowCheckedModeBanner: false,
        locale: locale,
        supportedLocales: _locales,
        localizationsDelegates: _delegates,
        builder: applyFont,
        theme: CupertinoThemeData(
          brightness: b,
          primaryColor: AppColors.emerald,
          textTheme: CupertinoTextThemeData(
            textStyle: TextStyle(fontFamily: font, fontSize: 17),
            navTitleTextStyle: TextStyle(
                fontFamily: font, fontSize: 17, fontWeight: FontWeight.w600),
            tabLabelTextStyle: TextStyle(fontFamily: font, fontSize: 10),
            actionTextStyle: TextStyle(fontFamily: font, fontSize: 17),
          ),
        ),
        home: const AppShell(),
      );
    }

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: locale,
      supportedLocales: _locales,
      localizationsDelegates: _delegates,
      builder: applyFont,
      theme: AppTheme.material(Brightness.light, font),
      darkTheme: AppTheme.material(Brightness.dark, font),
      themeMode: s.themeMode == 'light'
          ? ThemeMode.light
          : s.themeMode == 'dark'
              ? ThemeMode.dark
              : ThemeMode.system,
      home: const AppShell(),
    );
  }
}
