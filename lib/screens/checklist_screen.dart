import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/l10n/app_strings.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/formatters.dart';
import '../models/app_settings.dart';
import '../models/checklist_item.dart';
import '../models/finance_mode.dart';
import '../models/transaction_item.dart';
import '../state/finance_controller.dart';
import '../widgets/midnight_top_header.dart';
import '../widgets/minimal_card.dart';
import '../widgets/notification_bell_button.dart';
import '../widgets/ocean_glass_backdrop.dart';
import 'entry_sheet.dart';

enum _ChecklistFilter { all, pending, done }

class ChecklistScreen extends StatefulWidget {
  const ChecklistScreen({
    super.key,
    required this.controller,
    required this.onOpenDrawer,
    this.onBack,
  });

  final FinanceController controller;
  final VoidCallback onOpenDrawer;
  final VoidCallback? onBack;

  @override
  State<ChecklistScreen> createState() => _ChecklistScreenState();
}

class _ChecklistScreenState extends State<ChecklistScreen> {
  _ChecklistFilter _filter = _ChecklistFilter.all;

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final settings = controller.settings;
    final isBn = settings.isBengali;
    final strings = AppStrings(isBn);
    final mode = controller.activeMode;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;

    final allItems = controller.checklistForMode(mode);
    final doneCount = allItems.where((c) => c.isChecked).length;
    final totalCount = allItems.length;
    final remainingEstimate = controller.remainingChecklistEstimated(mode);
    final totalEstimate = controller.totalChecklistEstimated(mode);
    final progress = totalCount > 0 ? doneCount / totalCount : 0.0;

    final filtered = switch (_filter) {
      _ChecklistFilter.all => allItems,
      _ChecklistFilter.pending =>
        allItems.where((c) => !c.isChecked).toList(),
      _ChecklistFilter.done => allItems.where((c) => c.isChecked).toList(),
    };

    return OceanGlassBackdrop(
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: SafeArea(
              bottom: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  MidnightTopHeader(
                    userName: settings.userName,
                    isBengali: isBn,
                    onDarkBackground: isDark,
                    title: strings.checklistTitle,
                    alertCount: controller.triggeredAlerts(mode).length,
                    onToggleTheme: () => controller.setThemeChoice(
                      isDark ? AppThemeChoice.light : AppThemeChoice.dark,
                    ),
                    onOpenAlerts: () => showAlertsSheet(
                      context,
                      controller: controller,
                    ),
                    onBack: widget.onBack,
                    onOpenDrawer: widget.onOpenDrawer,
                  ),
                  FrostedGlassPanel(
                    useDarkHeroTint: true,
                    borderRadius: 24,
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${strings.checklistTitle} · ${strings.modeLabel(mode)}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.sageAqua.withAlpha(42),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: AppColors.sageAqua.withAlpha(110),
                                ),
                              ),
                              child: Text(
                                '$doneCount / $totalCount ${strings.completedLabel}',
                                style: const TextStyle(
                                  color: AppColors.sageAqua,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  fontFeatures: [FontFeature.tabularFigures()],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: _ChecklistStatTile(
                                label: strings.remainingEstimateLabel,
                                value: AppFormatters.formatCurrency(
                                  remainingEstimate,
                                  symbol: settings.currencySymbol,
                                ),
                                accent: AppColors.sageAqua,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _ChecklistStatTile(
                                label: strings.totalPlannedLabel,
                                value: AppFormatters.formatCurrency(
                                  totalEstimate,
                                  symbol: settings.currencySymbol,
                                ),
                                accent: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 6,
                            backgroundColor: Colors.white.withAlpha(24),
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              AppColors.sageAqua,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 2, 16, 110),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                Row(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _buildFilterChip(
                              label: strings.all,
                              selected: _filter == _ChecklistFilter.all,
                              onTap: () =>
                                  setState(() => _filter = _ChecklistFilter.all),
                            ),
                            _buildFilterChip(
                              label: strings.pendingLabel,
                              selected: _filter == _ChecklistFilter.pending,
                              onTap: () => setState(
                                () => _filter = _ChecklistFilter.pending,
                              ),
                            ),
                            _buildFilterChip(
                              label: strings.completedLabel,
                              selected: _filter == _ChecklistFilter.done,
                              onTap: () => setState(
                                () => _filter = _ChecklistFilter.done,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton.icon(
                      onPressed: () => _openAddSheet(context, mode),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                      ),
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: Text(strings.addChecklistItem),
                    ),
                  ],
                ),
                if (doneCount > 0) ...[
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: () {
                        HapticFeedback.selectionClick();
                        controller.clearCompletedChecklist(mode);
                      },
                      icon: const Icon(Icons.cleaning_services_outlined, size: 16),
                      label: Text('${strings.clearDoneLabel} ($doneCount)'),
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                if (filtered.isEmpty)
                  MinimalCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 28,
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.checklist_rounded,
                          size: 36,
                          color: scheme.primary.withAlpha(185),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          strings.noChecklistTitle,
                          style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          strings.noChecklistSubtitle,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            color: scheme.onSurface.withAlpha(150),
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  ...filtered.map((item) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Dismissible(
                        key: ValueKey('chk_${item.id}'),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          decoration: BoxDecoration(
                            color: AppColors.expense.withAlpha(42),
                            borderRadius: BorderRadius.circular(22),
                          ),
                          child: const Icon(
                            Icons.delete_outline_rounded,
                            color: AppColors.expense,
                          ),
                        ),
                        onDismissed: (_) =>
                            controller.deleteChecklistItem(item.id),
                        child: MinimalCard(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          onTap: () {
                            HapticFeedback.selectionClick();
                            controller.toggleChecklistItem(item.id);
                          },
                          child: Row(
                            children: [
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                width: 24,
                                height: 24,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  gradient: item.isChecked
                                      ? const LinearGradient(
                                          colors: [
                                            AppColors.sageAqua,
                                            AppColors.slateTeal,
                                          ],
                                        )
                                      : null,
                                  border: Border.all(
                                    color: item.isChecked
                                        ? AppColors.slateTeal
                                        : scheme.onSurface.withAlpha(90),
                                    width: 1.4,
                                  ),
                                ),
                                child: item.isChecked
                                    ? const Icon(
                                        Icons.check_rounded,
                                        size: 16,
                                        color: Colors.white,
                                      )
                                    : null,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.title,
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                        decoration: item.isChecked
                                            ? TextDecoration.lineThrough
                                            : null,
                                        color: item.isChecked
                                            ? scheme.onSurface.withAlpha(115)
                                            : scheme.onSurface,
                                      ),
                                    ),
                                    if (item.estimatedAmount != null &&
                                        item.estimatedAmount! > 0) ...[
                                      const SizedBox(height: 3),
                                      Text(
                                        AppFormatters.formatCurrency(
                                          item.estimatedAmount!,
                                          symbol: settings.currencySymbol,
                                        ),
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w700,
                                          color: item.isChecked
                                              ? scheme.onSurface.withAlpha(105)
                                              : scheme.primary,
                                          fontFeatures: const [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              Tooltip(
                                message: strings.logExpenseLabel,
                                child: IconButton(
                                  onPressed: () {
                                    showTransactionEntrySheet(
                                      context,
                                      controller: controller,
                                      initialType: TransactionType.expense,
                                      initialTitle: item.title,
                                      initialAmount: item.estimatedAmount,
                                    );
                                  },
                                  icon: Icon(
                                    Icons.receipt_long_outlined,
                                    size: 19,
                                    color: scheme.primary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
      ),
    );
  }

  Future<void> _openAddSheet(BuildContext context, FinanceMode mode) async {
    final controller = widget.controller;
    final created = await showModalBottomSheet<ChecklistItem>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Theme.of(context).brightness == Brightness.dark
          ? AppColors.darkSurface
          : AppColors.lavenderSheet,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => _AddChecklistSheet(
        mode: mode,
        settingsLanguageIsBn: controller.settings.isBengali,
        currencySymbol: controller.settings.currencySymbol,
      ),
    );
    if (created != null) {
      await controller.addChecklistItem(created);
    }
  }
}

class _ChecklistStatTile extends StatelessWidget {
  const _ChecklistStatTile({
    required this.label,
    required this.value,
    required this.accent,
  });

  final String label;
  final String value;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(14),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withAlpha(24)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white.withAlpha(170),
              fontSize: 11.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: accent,
              fontSize: 16,
              fontWeight: FontWeight.w800,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _AddChecklistSheet extends StatefulWidget {
  const _AddChecklistSheet({
    required this.mode,
    required this.settingsLanguageIsBn,
    required this.currencySymbol,
  });

  final FinanceMode mode;
  final bool settingsLanguageIsBn;
  final String currencySymbol;

  @override
  State<_AddChecklistSheet> createState() => _AddChecklistSheetState();
}

class _AddChecklistSheetState extends State<_AddChecklistSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();

  @override
  void dispose() {
    _titleCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings(widget.settingsLanguageIsBn);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(18, 16, 18, 20 + bottomInset),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Text(
                    strings.addChecklistItem,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _titleCtrl,
                autofocus: true,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: strings.titleLabel,
                  hintText: strings.checklistTitleHint,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return strings.emptyTitleError;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _amountCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: strings.estimatedCostOptional,
                  prefixText: '${widget.currencySymbol} ',
                ),
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: () {
                  if (!_formKey.currentState!.validate()) return;
                  final parsed = double.tryParse(_amountCtrl.text.trim());
                  final item = ChecklistItem(
                    id: 'chk_${DateTime.now().microsecondsSinceEpoch}',
                    mode: widget.mode,
                    title: _titleCtrl.text.trim(),
                    estimatedAmount:
                        (parsed != null && parsed > 0) ? parsed : null,
                    createdAt: DateTime.now(),
                  );
                  Navigator.of(context).pop(item);
                },
                icon: const Icon(Icons.check_rounded),
                label: Text(strings.saveEntry),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
