import 'package:dairy_app/core/sync/dairy_firestore_sync.dart';
import 'package:dairy_app/core/state/app_shell_controller.dart';
import 'package:dairy_app/core/state/locale_notifier.dart';
import 'package:dairy_app/core/state/selected_date_notifier.dart';
import 'package:dairy_app/core/state/selected_shift_notifier.dart';
import 'package:dairy_app/core/state/theme_mode_notifier.dart';
import 'package:dairy_app/data/repository/dairy_repository.dart';
import 'package:dairy_app/l10n/app_localizations.dart';
import 'package:dairy_app/main_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'fake_dairy_repository.dart';

void main() {
  testWidgets('Main shell smoke test with fake repository', (tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<DairyRepository>(create: (_) => FakeDairyRepository()),
          ChangeNotifierProvider<SelectedDateNotifier>(
            create: (_) => SelectedDateNotifier(),
          ),
          ChangeNotifierProvider<SelectedShiftNotifier>(
            create: (_) => SelectedShiftNotifier(),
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
          ChangeNotifierProvider<DairyFirestoreSync>(
            create: (_) => DairyFirestoreSync.disabled(),
          ),
        ],
        child: MaterialApp(
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: const MainShell(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    final nav = find.byType(NavigationBar);
    expect(
      find.descendant(of: nav, matching: find.text('Today')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: nav, matching: find.text('Customers')),
      findsOneWidget,
    );

    Future<void> tapBottomNav(String label) async {
      await tester.tap(
        find.descendant(
          of: nav,
          matching: find.text(label),
        ),
      );
      // Avoid pumpAndSettle: shell uses IndexedStack and ongoing animations
      // that never fully "idle" in the test environment.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
    }

    await tapBottomNav('Customers');
    await tapBottomNav('Month');
    await tapBottomNav('History');
    await tapBottomNav('Profile');
    await tapBottomNav('Today');
    expect(tester.takeException(), isNull);
  });
}
