import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/state/locale_notifier.dart';
import '../../../core/theme/theme.dart';
import '../../../widgets/dairy_app_bar.dart';
import '../../../core/utils/bill_payment_prefs.dart';
import '../../../core/utils/profile_prefs.dart';
import '../../../l10n/app_localizations.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _dairyController = TextEditingController();
  final _upiController = TextEditingController();
  final _payeeController = TextEditingController();

  String? _qrImagePath;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _nameController.text = prefs.getString(kProfileOwnerNameKey) ?? '';
      _phoneController.text = prefs.getString(kProfileOwnerPhoneKey) ?? '';
      _dairyController.text = prefs.getString(kProfileDairyNameKey) ?? '';
      _upiController.text = prefs.getString(kBillUpiVpaKey) ?? '';
      _payeeController.text = prefs.getString(kBillUpiPayeeNameKey) ?? '';
      _qrImagePath = prefs.getString(kProfileUpiQrImagePathKey);
      _loading = false;
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _dairyController.dispose();
    _upiController.dispose();
    _payeeController.dispose();
    super.dispose();
  }

  Future<void> _pickQrImage() async {
    final picker = ImagePicker();
    final x = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
      maxHeight: 800,
      imageQuality: 88,
    );
    if (x == null || !mounted) return;
    try {
      final dir = await getApplicationDocumentsDirectory();
      final folder = Directory(p.join(dir.path, 'dairy_profile'));
      await folder.create(recursive: true);
      final ext = p.extension(x.path).toLowerCase();
      final safeExt =
          (ext == '.png' || ext == '.jpg' || ext == '.jpeg') ? ext : '.jpg';
      final dest = File(p.join(folder.path, 'upi_qr$safeExt'));
      await File(x.path).copy(dest.path);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(kProfileUpiQrImagePathKey, dest.path);
      if (mounted) {
        setState(() => _qrImagePath = dest.path);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)!.profileSaveError(e.toString()),
            ),
          ),
        );
      }
    }
  }

  Future<void> _removeQrImage() async {
    final path = _qrImagePath;
    if (path != null) {
      try {
        final f = File(path);
        if (await f.exists()) await f.delete();
      } catch (_) {}
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(kProfileUpiQrImagePathKey);
    if (mounted) setState(() => _qrImagePath = null);
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(kProfileOwnerNameKey, _nameController.text.trim());
      await prefs.setString(
        kProfileOwnerPhoneKey,
        _phoneController.text.trim(),
      );
      await prefs.setString(
        kProfileDairyNameKey,
        _dairyController.text.trim(),
      );
      await prefs.setString(kBillUpiVpaKey, _upiController.text.trim());
      await prefs.setString(kBillUpiPayeeNameKey, _payeeController.text.trim());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.profileSaved)),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.profileSaveError(e.toString()))),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final localeNotifier = context.watch<LocaleNotifier>();

    if (_loading) {
      return Scaffold(
        appBar: DairyAppBar(title: l10n.profileTitle),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final qrPath = _qrImagePath;
    final qrFile = qrPath != null && File(qrPath).existsSync()
        ? File(qrPath)
        : null;

    return Scaffold(
      appBar: DairyAppBar(title: l10n.profileTitle),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.sm,
          AppSpacing.md,
          AppSpacing.xl,
        ),
        children: [
          Text(
            l10n.profileSectionPersonal,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                ),
          ),
          const SizedBox(height: AppSpacing.xs),
          TextField(
            controller: _nameController,
            decoration: InputDecoration(
              labelText: l10n.profileOwnerName,
              prefixIcon: const Icon(Icons.person_outline),
            ),
            textCapitalization: TextCapitalization.words,
          ),
          const SizedBox(height: AppSpacing.sm),
          TextField(
            controller: _phoneController,
            decoration: InputDecoration(
              labelText: l10n.profileOwnerPhone,
              prefixIcon: const Icon(Icons.phone_outlined),
            ),
            keyboardType: TextInputType.phone,
          ),
          const SizedBox(height: AppSpacing.lg - 4),
          Text(
            l10n.profileSectionBusiness,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                ),
          ),
          const SizedBox(height: AppSpacing.xs),
          TextField(
            controller: _dairyController,
            decoration: InputDecoration(
              labelText: l10n.profileDairyName,
              prefixIcon: const Icon(Icons.store_outlined),
            ),
            textCapitalization: TextCapitalization.words,
          ),
          const SizedBox(height: AppSpacing.lg - 4),
          Text(
            l10n.profileSectionPayment,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.profileUpiHelp,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextField(
            controller: _upiController,
            decoration: InputDecoration(
              labelText: l10n.profileUpiId,
              hintText: l10n.profileUpiHint,
              prefixIcon: const Icon(Icons.account_balance_wallet_outlined),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextField(
            controller: _payeeController,
            decoration: InputDecoration(
              labelText: l10n.profilePayeeName,
              hintText: l10n.profilePayeeHint,
              prefixIcon: const Icon(Icons.badge_outlined),
            ),
            textCapitalization: TextCapitalization.words,
          ),
          const SizedBox(height: AppSpacing.md),
          if (qrFile != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadii.sm),
              child: Image.file(
                qrFile,
                height: 160,
                fit: BoxFit.contain,
              ),
            ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _pickQrImage,
                  icon: const Icon(Icons.image_outlined),
                  label: Text(l10n.profileChooseQr),
                ),
              ),
              if (qrFile != null) ...[
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _removeQrImage,
                    icon: const Icon(Icons.delete_outline),
                    label: Text(l10n.profileRemoveQr),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            l10n.profileSectionLanguage,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                ),
          ),
          const SizedBox(height: AppSpacing.xs),
          SegmentedButton<int>(
            segments: [
              ButtonSegment(
                value: 0,
                label: Text(l10n.languageSystem),
                icon: const Icon(Icons.language, size: 18),
              ),
              ButtonSegment(
                value: 1,
                label: Text(l10n.languageEnglish),
              ),
              ButtonSegment(
                value: 2,
                label: Text(l10n.languageHindi),
              ),
            ],
            selected: {
              if (localeNotifier.locale == null)
                0
              else if (localeNotifier.locale!.languageCode == 'en')
                1
              else
                2,
            },
            onSelectionChanged: (s) {
              final v = s.first;
              if (v == 0) {
                localeNotifier.setSystemLocale();
              } else if (v == 1) {
                localeNotifier.setEnglish();
              } else {
                localeNotifier.setHindi();
              }
            },
          ),
          const SizedBox(height: AppSpacing.lg + 4),
          FilledButton(
            onPressed: _save,
            child: Text(l10n.profileSave),
          ),
        ],
      ),
    );
  }
}
