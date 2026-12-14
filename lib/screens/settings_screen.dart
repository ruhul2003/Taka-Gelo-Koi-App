import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/l10n/app_strings.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/formatters.dart';
import '../models/app_settings.dart';
import '../services/auth_service.dart';
import '../state/finance_controller.dart';
import '../widgets/minimal_card.dart';
import '../widgets/mode_switcher.dart';
import '../widgets/notification_bell_button.dart';
import '../widgets/ocean_glass_backdrop.dart';
import '../widgets/taka_logo.dart';
import 'pdf_report_sheet.dart';
import 'start_new_month_sheet.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.controller,
    required this.onOpenDrawer,
    this.onBack,
  });

  final FinanceController controller;
  final VoidCallback onOpenDrawer;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final settings = controller.settings;
    final isBn = settings.isBengali;
    final strings = AppStrings(isBn);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return OceanGlassBackdrop(
      child: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 110),
          children: [
            Row(
              children: [
                if (onBack != null) ...[
                  GlassIconButtonBox(
                    child: IconButton(
                      onPressed: onBack,
                      padding: const EdgeInsets.all(6),
                      constraints: const BoxConstraints(
                        minWidth: 38,
                        minHeight: 38,
                      ),
                      tooltip: isBn ? 'ফিরে যান' : 'Back',
                      icon: Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: scheme.onSurface,
                        size: 18,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                const TakaWalletLogo(size: 40),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    strings.navSettings,
                    style: const TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.4,
                    ),
                  ),
                ),
                GlassIconButtonBox(
                  child: IconButton(
                    onPressed: () => controller.setThemeChoice(
                      isDark ? AppThemeChoice.light : AppThemeChoice.dark,
                    ),
                    padding: const EdgeInsets.all(6),
                    constraints: const BoxConstraints(
                      minWidth: 38,
                      minHeight: 38,
                    ),
                    icon: Icon(
                      isDark
                          ? Icons.light_mode_outlined
                          : Icons.dark_mode_outlined,
                      color: scheme.onSurface,
                      size: 20,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GlassIconButtonBox(
                  child: NotificationBellButton(
                    count: controller.triggeredAlerts().length,
                    iconColor: scheme.onSurface,
                    tooltip: strings.alertsTitle,
                    onPressed: () => showAlertsSheet(
                      context,
                      controller: controller,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GlassIconButtonBox(
                  child: IconButton(
                    onPressed: onOpenDrawer,
                    padding: const EdgeInsets.all(6),
                    constraints: const BoxConstraints(
                      minWidth: 38,
                      minHeight: 38,
                    ),
                    icon: const Icon(Icons.menu_rounded, size: 22),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

          // Active Mode Switcher inside Settings
          _SectionTitle(
            title: isBn ? 'ফাইন্যান্স মোড' : 'Finance Mode',
          ),
          const SizedBox(height: 8),
          ModeSwitcher(
            activeMode: controller.activeMode,
            strings: strings,
            onSelected: controller.setActiveMode,
          ),
          const SizedBox(height: 18),

          // Profile Card
          MinimalCard(
            padding: const EdgeInsets.all(16),
            onTap: () => _editUserName(context, strings),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: scheme.primary.withAlpha(32),
                  child: Text(
                    settings.userName.isNotEmpty
                        ? settings.userName[0].toUpperCase()
                        : 'T',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: scheme.primary,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        settings.userName,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        strings.appSubtitle,
                        style: TextStyle(
                          fontSize: 13.5,
                          color: scheme.onSurface.withAlpha(155),
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.edit_outlined,
                  size: 18,
                  color: scheme.onSurface.withAlpha(150),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Appearance & Language
          _SectionTitle(title: strings.appearance),
          const SizedBox(height: 8),
          MinimalCard(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.palette_outlined, size: 18),
                        const SizedBox(width: 10),
                        Text(
                          strings.themeMode,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<AppThemeChoice>(
                        showSelectedIcon: false,
                        segments: [
                          ButtonSegment(
                            value: AppThemeChoice.dark,
                            label: Text(
                              strings.themeDark,
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                          ButtonSegment(
                            value: AppThemeChoice.light,
                            label: Text(
                              strings.themeLight,
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                          ButtonSegment(
                            value: AppThemeChoice.system,
                            label: Text(
                              strings.themeSystem,
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                        ],
                        selected: {settings.themeChoice},
                        onSelectionChanged: (values) =>
                            controller.setThemeChoice(values.first),
                      ),
                    ),
                  ],
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Divider(),
                ),
                Row(
                  children: [
                    const Icon(Icons.translate_rounded, size: 18),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        strings.language,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    SegmentedButton<AppLanguage>(
                      showSelectedIcon: false,
                      segments: const [
                        ButtonSegment(
                          value: AppLanguage.bn,
                          label: Text('বাংলা', style: TextStyle(fontSize: 12)),
                        ),
                        ButtonSegment(
                          value: AppLanguage.en,
                          label:
                              Text('English', style: TextStyle(fontSize: 12)),
                        ),
                      ],
                      selected: {settings.language},
                      onSelectionChanged: (values) =>
                          controller.setLanguage(values.first),
                    ),
                  ],
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Divider(),
                ),
                Row(
                  children: [
                    const Icon(Icons.currency_exchange_rounded, size: 18),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        strings.currency,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    DropdownButton<String>(
                      value: settings.currencySymbol,
                      underline: const SizedBox.shrink(),
                      items: const ['৳', '\$', '€', '£', '₹']
                          .map(
                            (sym) => DropdownMenuItem(
                              value: sym,
                              child: Text(
                                sym,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          controller.setCurrencySymbol(value);
                        }
                      },
                    ),
                  ],
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Divider(),
                ),
                InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => _editLowBalanceThreshold(context, strings),
                  child: Row(
                    children: [
                      const Icon(Icons.notifications_active_outlined, size: 18),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          strings.lowBalanceLimit,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                      Text(
                        settings.lowBalanceThreshold <= 0
                            ? strings.alertsOff
                            : AppFormatters.formatCurrency(
                                settings.lowBalanceThreshold,
                                symbol: settings.currencySymbol,
                              ),
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: scheme.primary,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.chevron_right_rounded, size: 18),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Data & Backup
          _SectionTitle(title: strings.dataManagement),
          const SizedBox(height: 8),
          MinimalCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: Column(
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.picture_as_pdf_rounded),
                  title: Text(
                    strings.exportPdf,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    '${strings.monthlyReport} / ${strings.yearlyReport}',
                    style: TextStyle(
                      fontSize: 12,
                      color: scheme.onSurface.withAlpha(145),
                    ),
                  ),
                  onTap: () => showPdfReportSheet(
                    context,
                    controller: controller,
                  ),
                ),
                const Divider(),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.event_repeat_rounded),
                  title: Text(
                    strings.startNewMonth,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  onTap: () => showStartNewMonthSheet(
                    context,
                    controller: controller,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Reset All Data & Delete Account in one container
          MinimalCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            borderColor: AppColors.expense.withAlpha(75),
            child: Column(
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.delete_sweep_outlined,
                    color: AppColors.expense,
                  ),
                  title: Text(
                    strings.clearAllData,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppColors.expense,
                    ),
                  ),
                  onTap: () => _confirmClear(context, strings),
                ),
                const Divider(),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.person_remove_outlined,
                    color: AppColors.expense,
                  ),
                  title: Text(
                    isBn ? 'অ্যাকাউন্ট মুছুন' : 'Delete Account',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppColors.expense,
                    ),
                  ),
                  onTap: () => _confirmDeleteAccount(context, strings),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Sign Out at bottom
          MinimalCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.logout_rounded),
              title: Text(
                strings.signOutLabel,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              trailing: Icon(
                Icons.chevron_right_rounded,
                color: scheme.onSurface.withAlpha(140),
              ),
              onTap: controller.signOut,
            ),
          ),
          ],
        ),
      ),
    );
  }

  Future<void> _editUserName(BuildContext context, AppStrings strings) async {
    final updatedName = await showDialog<String>(
      context: context,
      builder: (_) => _EditUserNameDialog(
        initialName: controller.settings.userName,
        strings: strings,
      ),
    );
    if (updatedName != null) {
      await controller.setUserName(updatedName);
    }
  }

  Future<void> _editLowBalanceThreshold(
    BuildContext context,
    AppStrings strings,
  ) async {
    final updated = await showDialog<double>(
      context: context,
      builder: (_) => _EditLowBalanceDialog(
        initialValue: controller.settings.lowBalanceThreshold.toStringAsFixed(0),
        currencySymbol: controller.settings.currencySymbol,
        strings: strings,
      ),
    );
    if (updated != null && updated >= 0) {
      await controller.setLowBalanceThreshold(updated);
    }
  }

  Future<void> _confirmClear(BuildContext context, AppStrings strings) async {
    final isBn = strings.isBn;
    final verified = await showDialog<bool>(
      context: context,
      builder: (_) => _SensitiveActionAuthDialog(
        controller: controller,
        title: strings.clearConfirmTitle,
        description: strings.clearConfirmBody,
        confirmLabel: strings.confirm,
        strings: strings,
      ),
    );
    if (verified == true) {
      await controller.clearAllData();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            content: Text(
              isBn ? 'সব হিসাব রিসেট করা হয়েছে' : 'All data has been reset',
            ),
          ),
        );
    }
  }

  Future<void> _confirmDeleteAccount(
    BuildContext context,
    AppStrings strings,
  ) async {
    final isBn = strings.isBn;
    final verified = await showDialog<bool>(
      context: context,
      builder: (_) => _SensitiveActionAuthDialog(
        controller: controller,
        title: isBn ? 'অ্যাকাউন্ট মুছে ফেলবেন?' : 'Delete account?',
        description: isBn
            ? 'এতে আপনার অ্যাকাউন্ট এবং সংরক্ষিত সব হিসাব স্থায়ীভাবে মুছে যাবে।'
            : 'This permanently deletes your account and all local finance records.',
        confirmLabel: strings.confirm,
        strings: strings,
      ),
    );
    if (verified == true) {
      try {
        await controller.deleteAccount();
      } on AuthFailure catch (e) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message)),
        );
      }
    }
  }
}

class _SensitiveActionAuthDialog extends StatefulWidget {
  const _SensitiveActionAuthDialog({
    required this.controller,
    required this.title,
    required this.description,
    required this.confirmLabel,
    required this.strings,
  });

  final FinanceController controller;
  final String title;
  final String description;
  final String confirmLabel;
  final AppStrings strings;

  @override
  State<_SensitiveActionAuthDialog> createState() =>
      _SensitiveActionAuthDialogState();
}

class _SensitiveActionAuthDialogState
    extends State<_SensitiveActionAuthDialog> {
  final TextEditingController _inputCtrl = TextEditingController();
  late bool _useOtp;
  bool _obscurePassword = true;
  bool _isVerifying = false;
  late String _otpCode;
  String? _error;

  @override
  void initState() {
    super.initState();
    _useOtp = !widget.controller.canVerifyWithPassword;
    _otpCode = _generateOtp();
  }

  @override
  void dispose() {
    _inputCtrl.dispose();
    super.dispose();
  }

  String _generateOtp() {
    final num = Random.secure().nextInt(900000) + 100000;
    return num.toString();
  }

  void _refreshOtp() {
    HapticFeedback.selectionClick();
    setState(() {
      _otpCode = _generateOtp();
      _error = null;
      if (_useOtp) _inputCtrl.clear();
    });
  }

  Future<void> _verifyAndConfirm() async {
    if (_isVerifying) return;
    final isBn = widget.strings.isBn;
    final value = _inputCtrl.text.trim();

    if (_useOtp) {
      if (value != _otpCode) {
        setState(() {
          _error = isBn
              ? 'সঠিক ৬ সংখ্যার OTP লিখুন'
              : 'Enter the exact 6-digit OTP code';
        });
        return;
      }
      Navigator.of(context).pop(true);
      return;
    }

    if (value.isEmpty) {
      setState(() {
        _error = isBn ? 'পাসওয়ার্ড লিখুন' : 'Please enter your password';
      });
      return;
    }

    setState(() {
      _isVerifying = true;
      _error = null;
    });
    try {
      await widget.controller.verifyCurrentPassword(value);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on AuthFailure catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = '$e');
    } finally {
      if (mounted) {
        setState(() => _isVerifying = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isBn = widget.strings.isBn;
    final scheme = Theme.of(context).colorScheme;
    final canUsePassword = widget.controller.canVerifyWithPassword;

    return AlertDialog(
      title: Text(widget.title),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.description,
              style: TextStyle(
                fontSize: 13,
                color: scheme.onSurface.withAlpha(175),
              ),
            ),
            const SizedBox(height: 14),
            SegmentedButton<bool>(
              showSelectedIcon: false,
              segments: [
                if (canUsePassword)
                  ButtonSegment(
                    value: false,
                    label: Text(
                      isBn ? 'পাসওয়ার্ড' : 'Password',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                ButtonSegment(
                  value: true,
                  label: Text(
                    isBn ? 'OTP কোড' : 'OTP',
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ],
              selected: {_useOtp},
              onSelectionChanged: (values) {
                setState(() {
                  _useOtp = values.first;
                  _error = null;
                  _inputCtrl.clear();
                });
              },
            ),
            const SizedBox(height: 12),
            if (_useOtp) ...[
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: scheme.primary.withAlpha(22),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: scheme.primary.withAlpha(65)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isBn ? 'ভেরিফিকেশন OTP' : 'Verification OTP',
                            style: TextStyle(
                              fontSize: 11,
                              color: scheme.onSurface.withAlpha(160),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _otpCode,
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 3,
                              color: scheme.primary,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: _refreshOtp,
                      tooltip: isBn ? 'নতুন OTP' : 'New OTP',
                      icon: const Icon(Icons.refresh_rounded, size: 20),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                key: const ValueKey('sensitive_auth_otp_field'),
                controller: _inputCtrl,
                autofocus: true,
                keyboardType: TextInputType.number,
                maxLength: 6,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  counterText: '',
                  labelText: isBn ? '৬ সংখ্যার OTP লিখুন' : 'Enter 6-digit OTP',
                  errorText: _error,
                ),
                onSubmitted: (_) => _verifyAndConfirm(),
              ),
            ] else ...[
              TextField(
                key: const ValueKey('sensitive_auth_password_field'),
                controller: _inputCtrl,
                autofocus: true,
                obscureText: _obscurePassword,
                decoration: InputDecoration(
                  labelText:
                      isBn ? 'অ্যাকাউন্ট পাসওয়ার্ড' : 'Account Password',
                  errorText: _error,
                  suffixIcon: IconButton(
                    onPressed: () => setState(
                      () => _obscurePassword = !_obscurePassword,
                    ),
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      size: 19,
                    ),
                  ),
                ),
                onSubmitted: (_) => _verifyAndConfirm(),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isVerifying ? null : () => Navigator.of(context).pop(false),
          child: Text(widget.strings.cancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: AppColors.expense),
          onPressed: _isVerifying ? null : _verifyAndConfirm,
          child: _isVerifying
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : Text(widget.confirmLabel),
        ),
      ],
    );
  }
}

class _EditUserNameDialog extends StatefulWidget {
  const _EditUserNameDialog({
    required this.initialName,
    required this.strings,
  });

  final String initialName;
  final AppStrings strings;

  @override
  State<_EditUserNameDialog> createState() => _EditUserNameDialogState();
}

class _EditUserNameDialogState extends State<_EditUserNameDialog> {
  late final TextEditingController _textCtrl;

  @override
  void initState() {
    super.initState();
    _textCtrl = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _textCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.strings.profileName),
      content: TextField(
        controller: _textCtrl,
        autofocus: true,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(widget.strings.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_textCtrl.text),
          child: Text(widget.strings.confirm),
        ),
      ],
    );
  }
}

class _EditLowBalanceDialog extends StatefulWidget {
  const _EditLowBalanceDialog({
    required this.initialValue,
    required this.currencySymbol,
    required this.strings,
  });

  final String initialValue;
  final String currencySymbol;
  final AppStrings strings;

  @override
  State<_EditLowBalanceDialog> createState() => _EditLowBalanceDialogState();
}

class _EditLowBalanceDialogState extends State<_EditLowBalanceDialog> {
  late final TextEditingController _textCtrl;

  @override
  void initState() {
    super.initState();
    _textCtrl = TextEditingController(text: widget.initialValue);
  }

  @override
  void dispose() {
    _textCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.strings.lowBalanceLimit),
      content: TextField(
        controller: _textCtrl,
        autofocus: true,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: InputDecoration(
          prefixText: '${widget.currencySymbol} ',
          helperText: '0 = ${widget.strings.alertsOff}',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(widget.strings.cancel),
        ),
        FilledButton(
          onPressed: () {
            final value = double.tryParse(_textCtrl.text.trim());
            Navigator.of(context).pop(value);
          },
          child: Text(widget.strings.confirm),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.7,
          color: scheme.onSurface.withAlpha(150),
        ),
      ),
    );
  }
}

/// Bottom sheet offering quick PDF export & new month actions from Home.
Future<void> showBackupOptionsSheet(
  BuildContext context, {
  required FinanceController controller,
}) async {
  final strings = AppStrings(controller.settings.isBengali);
  await showModalBottomSheet<void>(
    context: context,
    builder: (sheetContext) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              strings.dataManagement,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            ListTile(
              leading: const Icon(Icons.picture_as_pdf_rounded),
              title: Text(strings.exportPdf),
              onTap: () {
                Navigator.of(sheetContext).pop();
                showPdfReportSheet(
                  context,
                  controller: controller,
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.event_repeat_rounded),
              title: Text(strings.startNewMonth),
              onTap: () {
                Navigator.of(sheetContext).pop();
                showStartNewMonthSheet(
                  context,
                  controller: controller,
                );
              },
            ),
          ],
        ),
      ),
    ),
  );
}
