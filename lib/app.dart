import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'core/state/app_shell_controller.dart';
import 'core/sync/dairy_firestore_sync.dart';
import 'core/state/locale_notifier.dart';
import 'core/state/selected_date_notifier.dart';
import 'core/state/selected_shift_notifier.dart';
import 'core/state/theme_mode_notifier.dart';
import 'core/theme/theme.dart';
import 'data/repository/dairy_repository.dart';
import 'data/repository/firestore_dairy_repository.dart';
import 'features/splash/splash_screen.dart';
import 'l10n/app_localizations.dart';

class App extends StatelessWidget {
  const App({
    super.key,
    this.dairyRepository,
    this.enableLiveFirestoreSync = true,
  });

  /// When set (e.g. in tests), overrides the default [FirestoreDairyRepository].
  final DairyRepository? dairyRepository;

  /// When false, or when [dairyRepository] is non-null, [DairyFirestoreSync] is disabled.
  final bool enableLiveFirestoreSync;

  @override
  Widget build(BuildContext context) {
    final useLiveSync =
        dairyRepository == null && enableLiveFirestoreSync;
    return MultiProvider(
      providers: [
        Provider<DairyRepository>(
          create: (_) => dairyRepository ?? FirestoreDairyRepository(),
        ),
        ChangeNotifierProvider<SelectedDateNotifier>(
          create: (_) => SelectedDateNotifier(),
        ),
        ChangeNotifierProvider<SelectedShiftNotifier>(
          create: (_) => SelectedShiftNotifier(),
        ),
        ChangeNotifierProvider<DairyFirestoreSync>(
          create: (ctx) {
            if (!useLiveSync) return DairyFirestoreSync.disabled();
            return DairyFirestoreSync(
              firestore: FirebaseFirestore.instance,
              auth: FirebaseAuth.instance,
              dateNotifier: ctx.read<SelectedDateNotifier>(),
              shiftNotifier: ctx.read<SelectedShiftNotifier>(),
            );
          },
        ),
        ChangeNotifierProvider<ThemeModeNotifier>(
          create: (_) => ThemeModeNotifier(),
        ),
        ChangeNotifierProvider<LocaleNotifier>(
          create: (_) => LocaleNotifier(),
        ),
        ChangeNotifierProvider<AppShellController>(
          create: (_) => AppShellController(),
        ),
      ],
      child: const _AppMaterial(),
    );
  }
}

class _AppMaterial extends StatelessWidget {
  const _AppMaterial();

  @override
  Widget build(BuildContext context) {
    final themeMode = context.watch<ThemeModeNotifier>().themeMode;
    final appLocale = context.watch<LocaleNotifier>().locale;
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (ctx) => AppLocalizations.of(ctx)!.appTitle,
      locale: appLocale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      theme: buildAppLightTheme(),
      darkTheme: buildAppDarkTheme(),
      themeMode: themeMode,
      home: const SplashScreen(),
    );
  }
}
