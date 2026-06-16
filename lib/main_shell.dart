import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/services/sqlite_to_firestore_migration.dart';
import 'core/sync/dairy_firestore_sync.dart';
import 'core/state/app_shell_controller.dart';
import 'features/customers/screens/customers_screen.dart';
import 'features/history/screens/history_screen.dart';
import 'features/home/screens/home_screen.dart';
import 'features/month_summary/screens/month_summary_screen.dart';
import 'features/profile/screens/profile_screen.dart';
import 'l10n/app_localizations.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;
  AppShellController? _shellCtrl;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      SqliteToFirestoreMigration.runIfNeeded();
      if (!mounted) return;
      context.read<DairyFirestoreSync>().start();
    });
  }

  List<Widget> get _screens => [
        HomeScreen(
          currentTabIndex: _currentIndex,
          onNavigateToCustomers: () => setState(() => _currentIndex = 1),
          onOpenProfile: () => setState(() => _currentIndex = 4),
        ),
        const CustomersScreen(),
        const MonthSummaryScreen(),
        const HistoryScreen(),
        const ProfileScreen(),
      ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final shell = context.read<AppShellController>();
    if (_shellCtrl != shell) {
      _shellCtrl?.removeListener(_onShellRequest);
      _shellCtrl = shell;
      shell.addListener(_onShellRequest);
    }
  }

  void _onShellRequest() {
    final idx = _shellCtrl?.takePendingTabIndex();
    if (idx != null && mounted) {
      setState(() => _currentIndex = idx.clamp(0, _screens.length - 1));
    }
  }

  @override
  void dispose() {
    _shellCtrl?.removeListener(_onShellRequest);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (int index) {
          setState(() => _currentIndex = index);
        },
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.today_outlined),
            selectedIcon: const Icon(Icons.today),
            label: l10n.navToday,
          ),
          NavigationDestination(
            icon: const Icon(Icons.people_outlined),
            selectedIcon: const Icon(Icons.people),
            label: l10n.navCustomers,
          ),
          NavigationDestination(
            icon: const Icon(Icons.calendar_month_outlined),
            selectedIcon: const Icon(Icons.calendar_month),
            label: l10n.navMonth,
          ),
          NavigationDestination(
            icon: const Icon(Icons.history),
            selectedIcon: const Icon(Icons.history),
            label: l10n.navHistory,
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline),
            selectedIcon: const Icon(Icons.person),
            label: l10n.navProfile,
          ),
        ],
      ),
    );
  }
}
