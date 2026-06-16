import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/navigation/app_page_routes.dart';
import '../../../core/sync/dairy_firestore_sync.dart';
import '../../../core/theme/theme.dart';
import '../../../core/utils/upi_static_uri.dart';
import '../../../data/models/customer.dart';
import '../../../data/models/milk_shift.dart';
import '../../../data/models/milk_type.dart';
import '../../../core/services/dairy_export_service.dart';
import '../../../data/repository/dairy_repository.dart';
import 'customer_bill_screen.dart';
import 'customer_delivery_calendar_screen.dart';
import '../../../widgets/app_empty_state.dart';
import '../../../widgets/dairy_app_bar.dart';
import '../../../widgets/dairy_voice_search_field.dart';
import '../../../l10n/app_localizations.dart';
import '../../../widgets/scale_on_press.dart';
import '../widgets/customer_list_tile.dart';

class _CustomerFormResult {
  const _CustomerFormResult({
    required this.name,
    required this.phone,
    this.address,
    required this.shift,
    required this.milkType,
  });

  final String name;
  final String phone;
  final String? address;
  final MilkShift shift;
  final MilkType milkType;
}

class CustomersScreen extends StatefulWidget {
  const CustomersScreen({super.key});

  @override
  State<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends State<CustomersScreen> {
  List<Customer> _customers = [];
  bool _loading = true;
  final TextEditingController _searchController = TextEditingController();

  List<Customer> _filteredCustomers(List<Customer> source) {
    final q = _searchController.text.trim().toLowerCase();
    if (q.isEmpty) return source;
    return source.where((c) {
      if (c.name.toLowerCase().contains(q)) return true;
      final phone = c.phone?.toLowerCase() ?? '';
      if (phone.contains(q)) return true;
      final addr = c.address?.toLowerCase() ?? '';
      if (addr.contains(q)) return true;
      if (c.shift.displayLabel.toLowerCase().contains(q)) return true;
      if (c.milkType.displayLabel.toLowerCase().contains(q)) return true;
      return false;
    }).toList();
  }

  Future<void> _load() async {
    final repo = context.read<DairyRepository>();
    await _refreshWithRepo(repo);
  }

  Future<void> _refreshWithRepo(DairyRepository repo) async {
    setState(() => _loading = true);
    final list = await repo.getCustomers();
    if (mounted) {
      setState(() {
        _customers = list;
        _loading = false;
      });
    }
  }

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

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _showCustomerBottomSheet({Customer? existing}) async {
    final repo = context.read<DairyRepository>();
    final isEdit = existing != null;

    final result = await showModalBottomSheet<_CustomerFormResult?>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
          ),
          child: _CustomerFormBottomSheet(
            title: isEdit ? 'Edit customer' : 'Add customer',
            existing: existing,
          ),
        );
      },
    );

    if (result == null || !mounted) return;

    if (isEdit) {
      await repo.updateCustomer(
        existing.copyWith(
          name: result.name,
          phone: result.phone,
          address: result.address,
          shift: result.shift,
          milkType: result.milkType,
        ),
      );
    } else {
      await repo.insertCustomer(Customer(
        id: '',
        name: result.name,
        phone: result.phone,
        address: result.address,
        createdAt: DateTime.now().toIso8601String(),
        shift: result.shift,
        milkType: result.milkType,
      ));
    }
    if (mounted) {
      if (context.read<DairyFirestoreSync>().isDisabled) {
        _load();
      }
    }
  }

  Future<void> _confirmDelete(Customer customer) async {
    final repo = context.read<DairyRepository>();
    final count = await repo.getDeliveryCountForCustomer(customer.id);
    if (!mounted) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete customer?'),
        content: Text(
          count > 0
              ? '${customer.name} has $count delivery record(s). Deleting will remove the customer and all their delivery history.'
              : 'Remove ${customer.name}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      await repo.deleteCustomer(customer.id);
      if (!mounted) return;
      if (context.read<DairyFirestoreSync>().isDisabled) {
        // ignore: use_build_context_synchronously
        _refreshWithRepo(repo);
      }
    }
  }

  Future<void> _exportCsv() async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final repo = context.read<DairyRepository>();
      await DairyExportService.shareCsvExport(repo);
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text('Could not export CSV: $e')),
      );
    }
  }

  Future<void> _showUpiForBillsSettings() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    final vpaController = TextEditingController(
      text: prefs.getString(kBillUpiVpaKey) ?? '',
    );
    final payeeController = TextEditingController(
      text: prefs.getString(kBillUpiPayeeNameKey) ?? '',
    );
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('UPI on shared bills'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Shown on PDF bills as text and QR (no fixed amount). '
                'Leave UPI ID empty to omit payment details from the PDF.',
                style: TextStyle(fontSize: 13),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: vpaController,
                decoration: const InputDecoration(
                  labelText: 'UPI ID',
                  hintText: 'e.g. name@paytm',
                ),
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: payeeController,
                decoration: const InputDecoration(
                  labelText: 'Payee name',
                  hintText: 'Your name or business',
                ),
                textInputAction: TextInputAction.done,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      await prefs.setString(kBillUpiVpaKey, vpaController.text.trim());
      await prefs.setString(kBillUpiPayeeNameKey, payeeController.text.trim());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('UPI settings saved')),
        );
      }
    }
    vpaController.dispose();
    payeeController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final sync = context.watch<DairyFirestoreSync>();
    final useLiveSync = !sync.isDisabled;
    final source = useLiveSync ? sync.allCustomers : _customers;
    final loading = useLiveSync ? !sync.isHydrated : _loading;
    final filtered = _filteredCustomers(source);
    return Scaffold(
      appBar: DairyAppBar(
        title: 'Customers',
        actions: [
          PopupMenuButton<int>(
            icon: const Icon(Icons.more_vert),
            tooltip: 'Export, UPI for bills',
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 0,
                child: ListTile(
                  leading: Icon(Icons.table_chart_outlined),
                  title: Text('Export CSV (share)'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              const PopupMenuItem(
                value: 1,
                child: ListTile(
                  leading: Icon(Icons.qr_code_2_outlined),
                  title: Text('UPI on bills'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
            onSelected: (v) {
              if (v == 0) {
                _exportCsv();
              } else if (v == 1) {
                _showUpiForBillsSettings();
              }
            },
          ),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : source.isEmpty
              ? AppEmptyState(
                  icon: Icons.people_outline_rounded,
                  title: 'No customers',
                  subtitle: 'Tap + to add your first customer.',
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.md,
                        AppSpacing.xs,
                        AppSpacing.md,
                        AppSpacing.xxs,
                      ),
                      child: DairyVoiceSearchField(
                        controller: _searchController,
                        hintText: l10n.searchCustomersHint,
                        clearTooltip: l10n.clearSearchTooltip,
                        voiceTooltip: l10n.searchByVoiceTooltip,
                        speechNotAvailableMessage: l10n.speechSearchNotAvailable,
                        speechErrorMessage: l10n.speechSearchError,
                      ),
                    ),
                    Expanded(
                      child: filtered.isEmpty
                          ? AppEmptyState(
                              icon: Icons.search_off_rounded,
                              title: 'No matches',
                              subtitle: 'Try a different search.',
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.only(bottom: 88),
                              itemCount: filtered.length,
                              itemBuilder: (context, index) {
                                final customer = filtered[index];
                                return CustomerListTile(
                                  customer: customer,
                                  onTap: () {
                                    Navigator.of(context).push(
                                      AppPageRoutes.slideFade<void>(
                                        CustomerDeliveryCalendarScreen(
                                          customer: customer,
                                        ),
                                      ),
                                    );
                                  },
                                  onEdit: () =>
                                      _showCustomerBottomSheet(existing: customer),
                                  onBill: () {
                                    Navigator.of(context).push(
                                      AppPageRoutes.slideFade<void>(
                                        CustomerBillScreen(
                                          customer: customer,
                                        ),
                                      ),
                                    );
                                  },
                                  onDelete: () => _confirmDelete(customer),
                                );
                              },
                            ),
                    ),
                  ],
                ),
      floatingActionButton: ScaleOnPress(
        child: FloatingActionButton(
          tooltip: 'Add customer',
          onPressed: () => _showCustomerBottomSheet(),
          child: const Icon(Icons.add_rounded),
        ),
      ),
    );
  }
}

class _CustomerFormBottomSheet extends StatefulWidget {
  const _CustomerFormBottomSheet({
    required this.title,
    this.existing,
  });

  final String title;
  final Customer? existing;

  @override
  State<_CustomerFormBottomSheet> createState() =>
      _CustomerFormBottomSheetState();
}

class _CustomerFormBottomSheetState extends State<_CustomerFormBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _addressController;
  late MilkShift _shift;
  late MilkType _milkType;

  static final _tenDigits = RegExp(r'^\d{10}$');

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.existing?.name ?? '');
    _phoneController =
        TextEditingController(text: widget.existing?.phone ?? '');
    _addressController =
        TextEditingController(text: widget.existing?.address ?? '');
    _shift = widget.existing?.shift ?? MilkShift.morning;
    _milkType = widget.existing?.milkType ?? MilkType.cow;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  String? _validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter a name';
    }
    return null;
  }

  String? _validatePhone(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) {
      return 'Enter a 10-digit phone number';
    }
    if (v.length != 10) {
      return 'Phone must be exactly 10 digits';
    }
    if (!_tenDigits.hasMatch(v)) {
      return 'Use numbers only (10 digits)';
    }
    return null;
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final address = _addressController.text.trim();
    Navigator.of(context).pop(
      _CustomerFormResult(
        name: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        address: address.isEmpty ? null : address,
        shift: _shift,
        milkType: _milkType,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.title,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Name',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                autofocus: widget.existing == null,
                textCapitalization: TextCapitalization.words,
                validator: _validateName,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _phoneController,
                decoration: const InputDecoration(
                  labelText: 'Phone number',
                  hintText: '10 digits',
                  prefixIcon: Icon(Icons.phone_outlined),
                  counterText: '',
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(10),
                ],
                validator: _validatePhone,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _addressController,
                decoration: const InputDecoration(
                  labelText: 'Address',
                  prefixIcon: Icon(Icons.home_outlined),
                  alignLabelWithHint: true,
                ),
                maxLines: 3,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: 16),
              Text(
                'Delivery shift',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              SegmentedButton<MilkShift>(
                segments: const [
                  ButtonSegment(
                    value: MilkShift.morning,
                    label: Text('Morning'),
                    icon: Icon(Icons.wb_sunny_outlined),
                  ),
                  ButtonSegment(
                    value: MilkShift.evening,
                    label: Text('Evening'),
                    icon: Icon(Icons.nights_stay_outlined),
                  ),
                ],
                selected: {_shift},
                onSelectionChanged: (Set<MilkShift> selected) {
                  setState(() => _shift = selected.first);
                },
              ),
              const SizedBox(height: 16),
              Text(
                'Type of milk',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              SegmentedButton<MilkType>(
                segments: const [
                  ButtonSegment(
                    value: MilkType.cow,
                    label: Text('Cow'),
                  ),
                  ButtonSegment(
                    value: MilkType.buffalo,
                    label: Text('Buffalo'),
                  ),
                ],
                selected: {_milkType},
                onSelectionChanged: (Set<MilkType> selected) {
                  setState(() => _milkType = selected.first);
                },
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: _submit,
                      child: Text(widget.existing != null ? 'Save' : 'Add'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
