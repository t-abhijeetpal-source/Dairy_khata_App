import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/navigation/app_page_routes.dart';
import '../../../core/services/google_auth_service.dart';
import '../../../core/sync/dairy_firestore_sync.dart';
import '../../../core/state/selected_date_notifier.dart';
import '../../../core/state/selected_shift_notifier.dart';
import '../../../core/state/theme_mode_notifier.dart';
import '../../../l10n/app_localizations.dart';
import '../../../l10n/localized_models.dart';
import '../../../core/utils/date_utils.dart' as app_date;
import '../../../data/models/customer.dart';
import '../../../data/models/delivery.dart';
import '../../../data/models/milk_shift.dart';
import '../../../data/repository/dairy_repository.dart';
import '../../auth/login_screen.dart';
import '../../voice_assistant/controllers/voice_assistant_controller.dart';
import '../../voice_assistant/screens/voice_assistant_screen.dart';
import '../widgets/customer_row.dart';
import '../widgets/date_header.dart';
import '../../../core/theme/theme.dart';
import '../../../widgets/dairy_app_bar.dart';
import '../../../widgets/dairy_voice_search_field.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    this.onNavigateToCustomers,
    this.onOpenProfile,
    this.currentTabIndex = 0,
  });

  final VoidCallback? onNavigateToCustomers;
  final VoidCallback? onOpenProfile;

  /// Shell tab index; when this becomes `0`, home reloads so new customers appear.
  final int currentTabIndex;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Customer> _customers = [];
  List<DeliveryWithCustomer> _deliveries = [];
  bool _loading = true;
  String? _error;
  bool _anyCustomersExistInDb = false;
  SelectedDateNotifier? _dateNotifier;
  SelectedShiftNotifier? _shiftNotifier;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() => setState(() {}));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (context.read<DairyFirestoreSync>().isDisabled) {
        _load();
      }
    });
  }

  List<Customer> _filteredBySearch(List<Customer> list) {
    final q = _searchController.text.trim().toLowerCase();
    if (q.isEmpty) return list;
    return list.where((c) => c.name.toLowerCase().contains(q)).toList();
  }

  Future<void> _load() async {
    final repo = context.read<DairyRepository>();
    final dateNotifier = context.read<SelectedDateNotifier>();
    final shiftNotifier = context.read<SelectedShiftNotifier>();
    final dateStr = app_date.AppDateUtils.toStorageDate(dateNotifier.selectedDate);
    final shift = shiftNotifier.shift;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        repo.getCustomers(shift: shift),
        repo.getDeliveriesForDate(dateStr, shift: shift),
      ]);
      final customers = results[0] as List<Customer>;
      final deliveries = results[1] as List<DeliveryWithCustomer>;
      var anyInDb = customers.isNotEmpty;
      if (!anyInDb) {
        final all = await repo.getCustomers();
        anyInDb = all.isNotEmpty;
      }
      if (mounted) {
        setState(() {
          _customers = customers;
          _deliveries = deliveries;
          _anyCustomersExistInDb = anyInDb;
          _loading = false;
        });
      }
    } catch (e, st) {
      if (kDebugMode) {
        debugPrint('HomeScreen._load error: $e');
        debugPrintStack(stackTrace: st);
      }
      if (mounted) {
        setState(() {
          _error = AppLocalizations.of(context)!.homeErrorLoad;
          _loading = false;
        });
      }
    }
  }

  @override
  void didUpdateWidget(covariant HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.currentTabIndex == 0 && oldWidget.currentTabIndex != 0) {
      if (!mounted) return;
      final sync = context.read<DairyFirestoreSync>();
      if (sync.isDisabled) {
        _load();
      } else {
        sync.refreshFromServer();
      }
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final dateNotifier = context.read<SelectedDateNotifier>();
    if (_dateNotifier != dateNotifier) {
      _dateNotifier?.removeListener(_onSelectedDateChanged);
      _dateNotifier = dateNotifier;
      dateNotifier.addListener(_onSelectedDateChanged);
    }
    final shiftNotifier = context.read<SelectedShiftNotifier>();
    if (_shiftNotifier != shiftNotifier) {
      _shiftNotifier?.removeListener(_onSelectedShiftChanged);
      _shiftNotifier = shiftNotifier;
      shiftNotifier.addListener(_onSelectedShiftChanged);
    }
  }

  void _onSelectedDateChanged() {
    if (context.read<DairyFirestoreSync>().isDisabled) {
      _load();
    }
  }

  void _onSelectedShiftChanged() {
    if (context.read<DairyFirestoreSync>().isDisabled) {
      _load();
    }
  }

  void _openVoiceAssistant(BuildContext context) {
    final dateNotifier = context.read<SelectedDateNotifier>();
    final shiftNotifier = context.read<SelectedShiftNotifier>();
    final dateStr =
        app_date.AppDateUtils.toStorageDate(dateNotifier.selectedDate);
    final controller = VoiceAssistantController();
    Navigator.of(context)
        .push(
      AppPageRoutes.slideFade(
        VoiceAssistantScreen(
          controller: controller,
          contextDate: dateStr,
          contextShift: shiftNotifier.shift.toStorage(),
        ),
      ),
    )
        .then((_) => controller.dispose());
  }

  @override
  void dispose() {
    _searchController.dispose();
    _dateNotifier?.removeListener(_onSelectedDateChanged);
    _shiftNotifier?.removeListener(_onSelectedShiftChanged);
    super.dispose();
  }

  Future<void> _pickDate() async {
    final dateNotifier = context.read<SelectedDateNotifier>();
    final picked = await showDatePicker(
      context: context,
      initialDate: dateNotifier.selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      dateNotifier.selectedDate = picked;
    }
  }

  static Delivery? _deliveryForCustomer(
    List<DeliveryWithCustomer> rows,
    String customerId,
  ) {
    try {
      return rows
          .firstWhere((d) => d.delivery.customerId == customerId)
          .delivery;
    } catch (_) {
      return null;
    }
  }

  Future<void> _confirmCopyFromPreviousDay() async {
    final l10n = AppLocalizations.of(context)!;
    final dateNotifier = context.read<SelectedDateNotifier>();
    final shiftNotifier = context.read<SelectedShiftNotifier>();
    final target = app_date.AppDateUtils.toStorageDate(dateNotifier.selectedDate);
    final prevDay = dateNotifier.selectedDate.subtract(const Duration(days: 1));
    final source = app_date.AppDateUtils.toStorageDate(prevDay);
    final shiftLabel = localizedShiftLabel(shiftNotifier.shift, context);

    var overwrite = false;
    final go = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setLocal) {
          return AlertDialog(
            title: Text(l10n.dialogCopyPreviousTitle),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.dialogCopyPreviousBody(
                    shiftLabel,
                    app_date.AppDateUtils.toDisplayDate(prevDay),
                    app_date.AppDateUtils.toDisplayDate(dateNotifier.selectedDate),
                  ),
                ),
                const SizedBox(height: 12),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.overwriteExistingTitle),
                  subtitle: Text(l10n.overwriteExistingSubtitle),
                  value: overwrite,
                  onChanged: (v) => setLocal(() => overwrite = v),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(l10n.cancel),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(l10n.copy),
              ),
            ],
          );
        },
      ),
    );
    if (go != true || !mounted) return;
    if (overwrite) {
      final sure = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l10n.overwriteRowsTitle),
          content: Text(l10n.overwriteRowsBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(ctx).colorScheme.error,
              ),
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l10n.overwrite),
            ),
          ],
        ),
      );
      if (sure != true || !mounted) return;
    }

    final repo = context.read<DairyRepository>();
    try {
      final result = await repo.copyDeliveriesFromDateToDate(
        fromDate: source,
        toDate: target,
        shift: shiftNotifier.shift,
        overwriteExisting: overwrite,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)!.snackCopyResult(
              result.applied,
              result.skipped,
            ),
          ),
        ),
      );
      final sync = context.read<DairyFirestoreSync>();
      if (sync.isDisabled) {
        await _load();
      } else {
        await sync.refreshFromServer();
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)!.snackCopyFailed(e.toString()),
          ),
        ),
      );
    }
  }

  Future<void> _confirmMarkAllPresent() async {
    final l10n = AppLocalizations.of(context)!;
    final dateNotifier = context.read<SelectedDateNotifier>();
    final shiftNotifier = context.read<SelectedShiftNotifier>();
    final dateStr = app_date.AppDateUtils.toStorageDate(dateNotifier.selectedDate);
    final shiftLabel = localizedShiftLabel(shiftNotifier.shift, context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.dialogMarkEveryoneTitle),
        content: Text(
          l10n.dialogMarkEveryoneBody(
            shiftLabel,
            app_date.AppDateUtils.toDisplayDate(dateNotifier.selectedDate),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.markAllPresentButton),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final repo = context.read<DairyRepository>();
    try {
      final n = await repo.markAllPresentForDate(
        date: dateStr,
        shift: shiftNotifier.shift,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.snackMarkUpdated(n)),
        ),
      );
      final sync = context.read<DairyFirestoreSync>();
      if (sync.isDisabled) {
        await _load();
      } else {
        await sync.refreshFromServer();
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)!.snackMarkFailed(e.toString()),
          ),
        ),
      );
    }
  }

  /// Signs out of Firebase + Google and returns to [LoginScreen]; stack cleared
  /// so the user cannot navigate back into [MainShell].
  Future<void> _signOutWithGoogle() async {
    final l10n = AppLocalizations.of(context)!;
    try {
      context.read<DairyFirestoreSync>().stop();
      await GoogleAuthService.instance.signOut();
      if (!mounted) return;
      Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
        (_) => false,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.authSignOutFailed(e.toString()))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final dateNotifier = context.watch<SelectedDateNotifier>();
    final shiftNotifier = context.watch<SelectedShiftNotifier>();
    final themeModeNotifier = context.watch<ThemeModeNotifier>();
    final sync = context.watch<DairyFirestoreSync>();
    final useLiveSync = !sync.isDisabled;
    final dateStr = app_date.AppDateUtils.toStorageDate(dateNotifier.selectedDate);
    final theme = Theme.of(context);
    final customers = useLiveSync
        ? sync.customersForShift(shiftNotifier.shift)
        : _customers;
    final deliveries =
        useLiveSync ? sync.homeDeliveries(shiftNotifier.shift) : _deliveries;
    final loading = useLiveSync ? !sync.isHydrated : _loading;
    final error = useLiveSync ? sync.errorMessage : _error;
    final anyInDb =
        useLiveSync ? sync.anyCustomerInDb : _anyCustomersExistInDb;
    final visibleCustomers = _filteredBySearch(customers);

    void onSavedOrRefresh() {
      if (context.read<DairyFirestoreSync>().isDisabled) {
        _load();
      }
    }

    Future<void> onPullRefresh() async {
      final s = context.read<DairyFirestoreSync>();
      if (s.isDisabled) {
        await _load();
      } else {
        await s.refreshFromServer();
      }
    }

    return Scaffold(
      appBar: DairyAppBar(
        title: l10n.homeTitle,
        actions: [
          IconButton(
            tooltip: l10n.voiceAssistantOpen,
            icon: const Icon(Icons.mic),
            onPressed: () => _openVoiceAssistant(context),
          ),
          PopupMenuButton<int>(
            tooltip: l10n.moreOptionsTooltip,
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 10,
                child: ListTile(
                  leading: const Icon(Icons.brightness_auto_outlined),
                  title: Text(l10n.themeSystem),
                  trailing: themeModeNotifier.themeMode == ThemeMode.system
                      ? Icon(Icons.check, color: theme.colorScheme.primary)
                      : null,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              PopupMenuItem(
                value: 11,
                child: ListTile(
                  leading: const Icon(Icons.light_mode_outlined),
                  title: Text(l10n.themeLight),
                  trailing: themeModeNotifier.themeMode == ThemeMode.light
                      ? Icon(Icons.check, color: theme.colorScheme.primary)
                      : null,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              PopupMenuItem(
                value: 12,
                child: ListTile(
                  leading: const Icon(Icons.dark_mode_outlined),
                  title: Text(l10n.themeDark),
                  trailing: themeModeNotifier.themeMode == ThemeMode.dark
                      ? Icon(Icons.check, color: theme.colorScheme.primary)
                      : null,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              const PopupMenuDivider(),
              PopupMenuItem(
                value: 15,
                child: ListTile(
                  leading: const Icon(Icons.person_outline),
                  title: Text(l10n.openProfile),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              const PopupMenuDivider(),
              PopupMenuItem(
                value: 20,
                child: ListTile(
                  leading: const Icon(Icons.copy_outlined),
                  title: Text(l10n.copyPreviousDay),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              PopupMenuItem(
                value: 21,
                child: ListTile(
                  leading: const Icon(Icons.done_all_outlined),
                  title: Text(l10n.markAllPresent),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              const PopupMenuDivider(),
              PopupMenuItem(
                value: 30,
                child: ListTile(
                  leading: const Icon(Icons.logout_rounded),
                  title: Text(l10n.signOut),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
            onSelected: (v) {
              if (v == 10) {
                themeModeNotifier.setThemeMode(ThemeMode.system);
              } else if (v == 11) {
                themeModeNotifier.setThemeMode(ThemeMode.light);
              } else if (v == 12) {
                themeModeNotifier.setThemeMode(ThemeMode.dark);
              } else if (v == 15) {
                widget.onOpenProfile?.call();
              } else if (v == 20) {
                _confirmCopyFromPreviousDay();
              } else if (v == 21) {
                _confirmMarkAllPresent();
              } else if (v == 30) {
                _signOutWithGoogle();
              }
            },
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DateHeader(
            date: dateNotifier.selectedDate,
            onTap: _pickDate,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.xs,
              AppSpacing.md,
              AppSpacing.xxs,
            ),
            child: SegmentedButton<MilkShift>(
              segments: [
                ButtonSegment(
                  value: MilkShift.morning,
                  label: Text(l10n.shiftMorning),
                  icon: const Icon(Icons.wb_sunny_outlined),
                ),
                ButtonSegment(
                  value: MilkShift.evening,
                  label: Text(l10n.shiftEvening),
                  icon: const Icon(Icons.nights_stay_outlined),
                ),
              ],
              selected: {shiftNotifier.shift},
              onSelectionChanged: (Set<MilkShift> selected) {
                shiftNotifier.shift = selected.first;
              },
            ),
          ),
          if (customers.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.xxs,
                AppSpacing.md,
                AppSpacing.xxs,
              ),
              child: DairyVoiceSearchField(
                controller: _searchController,
                hintText: l10n.searchCustomerHint,
                clearTooltip: l10n.clearSearchTooltip,
                voiceTooltip: l10n.searchByVoiceTooltip,
                speechNotAvailableMessage: l10n.speechSearchNotAvailable,
                speechErrorMessage: l10n.speechSearchError,
              ),
            ),
          Expanded(
            child: loading
                ? const Center(child: CircularProgressIndicator())
                : error != null
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.cloud_off_outlined,
                                size: 48,
                                color: theme.colorScheme.outline,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                error,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodyLarge,
                              ),
                              const SizedBox(height: 16),
                              FilledButton(
                                onPressed: () {
                                  if (context
                                      .read<DairyFirestoreSync>()
                                      .isDisabled) {
                                    _load();
                                  } else {
                                    context
                                        .read<DairyFirestoreSync>()
                                        .refreshFromServer();
                                  }
                                },
                                child: Text(l10n.retry),
                              ),
                            ],
                          ),
                        ),
                      )
                    : customers.isEmpty
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.people_outlined,
                                    size: 64,
                                    color: theme.colorScheme.outline,
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    anyInDb
                                        ? l10n.noShiftCustomers(
                                            localizedShiftLabel(
                                              shiftNotifier.shift,
                                              context,
                                            ),
                                          )
                                        : l10n.noCustomersYet,
                                    style: theme.textTheme.titleLarge,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    anyInDb
                                        ? l10n.hintAddCustomersShift
                                        : l10n.hintAddCustomersEmpty,
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 24),
                                  if (widget.onNavigateToCustomers != null)
                                    FilledButton.icon(
                                      onPressed: widget.onNavigateToCustomers,
                                      icon: const Icon(Icons.add),
                                      label: Text(l10n.addCustomers),
                                    ),
                                ],
                              ),
                            ),
                          )
                        : visibleCustomers.isEmpty
                            ? Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(24),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.search_off_outlined,
                                        size: 56,
                                        color: theme.colorScheme.outline,
                                      ),
                                      const SizedBox(height: 12),
                                      Text(
                                        l10n.noNameMatches,
                                        style: theme.textTheme.titleMedium,
                                      ),
                                    ],
                                  ),
                                ),
                              )
                            : RefreshIndicator(
                                onRefresh: onPullRefresh,
                                child: ListView.builder(
                                  padding: const EdgeInsets.only(
                                    top: AppSpacing.xs,
                                    bottom: AppSpacing.lg,
                                  ),
                                  itemCount: visibleCustomers.length,
                                  itemBuilder: (context, index) {
                                    final customer = visibleCustomers[index];
                                    return CustomerRow(
                                      customer: customer,
                                      date: dateStr,
                                      existingDelivery: _deliveryForCustomer(
                                        deliveries,
                                        customer.id,
                                      ),
                                      onSaved: onSavedOrRefresh,
                                    );
                                  },
                                ),
                              ),
          ),
        ],
      ),
    );
  }
}
