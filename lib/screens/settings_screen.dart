import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/l10n/app_strings.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/formatters.dart';
import '../models/app_settings.dart';
import '../models/finance_mode.dart';
import '../state/finance_controller.dart';
import '../widgets/minimal_card.dart';
import '../widgets/mode_switcher.dart';
import '../widgets/taka_logo.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.controller,
    required this.onEditBudget,
    required this.onOpenDrawer,
  });

  final FinanceController controller;
  final Future<void> Function(FinanceMode mode) onEditBudget;
  final VoidCallback onOpenDrawer;

  @override
  Widget build(BuildContext context) {
    final settings = controller.settings;
    final isBn = settings.isBengali;
    final strings = AppStrings(isBn);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 110),
        children: [
          Row(
            children: [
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
              IconButton(
                onPressed: () => controller.setThemeChoice(
                  isDark ? AppThemeChoice.light : AppThemeChoice.dark,
                ),
                icon: Icon(
                  isDark
                      ? Icons.light_mode_outlined
                      : Icons.dark_mode_outlined,
                  size: 22,
                ),
              ),
              IconButton(
                onPressed: onOpenDrawer,
                icon: const Icon(Icons.menu_rounded, size: 24),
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
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Monthly Budgets per Mode
          _SectionTitle(title: strings.budgetPreferences),
          const SizedBox(height: 8),
          MinimalCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: Column(
              children: FinanceMode.values.map((mode) {
                final isLast = mode == FinanceMode.values.last;
                return Column(
                  children: [
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        strings.modeFullTitle(mode),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            AppFormatters.formatCurrency(
                              settings.budgetFor(mode),
                              symbol: settings.currencySymbol,
                            ),
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: scheme.primary,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(Icons.chevron_right_rounded, size: 18),
                        ],
                      ),
                      onTap: () => onEditBudget(mode),
                    ),
                    if (!isLast) const Divider(),
                  ],
                );
              }).toList(),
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
                  leading: Icon(Icons.auto_awesome_outlined,
                      color: scheme.primary),
                  title: Text(
                    strings.loadSampleData,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    strings.loadSampleSubtitle,
                    style: const TextStyle(fontSize: 12),
                  ),
                  onTap: () async {
                    await controller.loadDemoData();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(strings.demoLoadedMsg)),
                      );
                    }
                  },
                ),
                const Divider(),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.data_object_rounded),
                  title: Text(
                    strings.exportJson,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  onTap: () => _showExportDialog(
                    context,
                    title: strings.exportJson,
                    content: controller.exportAsJson(),
                    strings: strings,
                  ),
                ),
                const Divider(),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.table_chart_outlined),
                  title: Text(
                    strings.exportCsv,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  onTap: () => _showExportDialog(
                    context,
                    title: strings.exportCsv,
                    content: controller.exportAsCsv(),
                    strings: strings,
                  ),
                ),
                const Divider(),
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
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _editUserName(BuildContext context, AppStrings strings) async {
    final textCtrl =
        TextEditingController(text: controller.settings.userName);
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(strings.profileName),
        content: TextField(
          controller: textCtrl,
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(strings.cancel),
          ),
          FilledButton(
            onPressed: () {
              controller.setUserName(textCtrl.text);
              Navigator.of(dialogContext).pop();
            },
            child: Text(strings.confirm),
          ),
        ],
      ),
    );
    textCtrl.dispose();
  }

  Future<void> _showExportDialog(
    BuildContext context, {
    required String title,
    required String content,
    required AppStrings strings,
  }) async {
    await Clipboard.setData(ClipboardData(text: content));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(strings.copiedToClipboard)),
    );
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: SelectableText(
              content,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 11.5),
            ),
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(strings.confirm),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmClear(BuildContext context, AppStrings strings) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(strings.clearConfirmTitle),
        content: Text(strings.clearConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(strings.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.expense),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(strings.confirm),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await controller.clearAllData();
    }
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
