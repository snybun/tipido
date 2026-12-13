import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/tipido_primary_button.dart';
import '../../../core/widgets/tipido_secondary_button.dart';
import '../../../core/widgets/tipido_text_field.dart';
import '../models/budget_models.dart';

Future<BudgetPlan?> showBudgetEditorSheet(
  BuildContext context, {
  required BudgetPlan currentPlan,
}) {
  return showModalBottomSheet<BudgetPlan>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.bgSurface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppRadius.cardValue),
      ),
    ),
    builder: (context) => _BudgetEditorContent(currentPlan: currentPlan),
  );
}

class _BudgetEditorContent extends StatefulWidget {
  const _BudgetEditorContent({required this.currentPlan});

  final BudgetPlan currentPlan;

  @override
  State<_BudgetEditorContent> createState() => _BudgetEditorContentState();
}

class _BudgetEditorContentState extends State<_BudgetEditorContent> {
  late final TextEditingController _dailyController;
  late final TextEditingController _weeklyController;
  late final TextEditingController _monthlyController;
  late bool _remindersEnabled;
  late int _thresholdPercent;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _dailyController = TextEditingController(
      text: _formatInitial(widget.currentPlan.dailyLimit),
    );
    _weeklyController = TextEditingController(
      text: _formatInitial(widget.currentPlan.weeklyLimit),
    );
    _monthlyController = TextEditingController(
      text: _formatInitial(widget.currentPlan.monthlyLimit),
    );
    _remindersEnabled = widget.currentPlan.remindersEnabled;
    _thresholdPercent = widget.currentPlan.reminderThresholdPercent;
  }

  String _formatInitial(double? value) {
    if (value == null || value <= 0) {
      return '';
    }
    return value == value.roundToDouble()
        ? value.round().toString()
        : value.toStringAsFixed(2);
  }

  @override
  void dispose() {
    _dailyController.dispose();
    _weeklyController.dispose();
    _monthlyController.dispose();
    super.dispose();
  }

  double? _parseOptionalLimit(String raw, String label) {
    final cleaned = raw.trim().replaceAll(',', '');
    if (cleaned.isEmpty) {
      return null;
    }
    final parsed = double.tryParse(cleaned);
    if (parsed == null || parsed <= 0) {
      throw FormatException('Enter a valid $label budget greater than 0.');
    }
    return parsed;
  }

  void _save() {
    try {
      final daily = _parseOptionalLimit(_dailyController.text, 'daily');
      final weekly = _parseOptionalLimit(_weeklyController.text, 'weekly');
      final monthly = _parseOptionalLimit(_monthlyController.text, 'monthly');

      Navigator.of(context).pop(
        BudgetPlan(
          dailyLimit: daily,
          weeklyLimit: weekly,
          monthlyLimit: monthly,
          remindersEnabled: _remindersEnabled,
          reminderThresholdPercent: _thresholdPercent,
        ),
      );
    } on FormatException catch (error) {
      setState(() => _errorMessage = error.message);
    }
  }

  void _clearAll() {
    Navigator.of(context).pop(
      BudgetPlan(
        dailyLimit: null,
        weeklyLimit: null,
        monthlyLimit: null,
        remindersEnabled: _remindersEnabled,
        reminderThresholdPercent: _thresholdPercent,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.lg,
        AppSpacing.xl,
        AppSpacing.xl + bottomInset,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: const BoxDecoration(
                  color: AppColors.borderSubtle,
                  borderRadius: AppRadius.full,
                ),
              ),
            ),
            AppSpacing.vMd,
            const Text('Edit Budget Limits', style: AppTextStyles.heading3),
            AppSpacing.vXxs,
            const Text(
              'Set separate daily, weekly, and monthly limits. Leave any field empty to disable that period.',
              style: AppTextStyles.bodySmall,
            ),
            AppSpacing.vMd,
            TipidoTextField(
              controller: _dailyController,
              labelText: 'Daily Budget (₱)',
              hintText: 'e.g. 600',
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              textInputAction: TextInputAction.next,
            ),
            AppSpacing.vSm,
            TipidoTextField(
              controller: _weeklyController,
              labelText: 'Weekly Budget (₱)',
              hintText: 'e.g. 3500',
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              textInputAction: TextInputAction.next,
            ),
            AppSpacing.vSm,
            TipidoTextField(
              controller: _monthlyController,
              labelText: 'Monthly Budget (₱)',
              hintText: 'e.g. 12000',
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _save(),
            ),
            AppSpacing.vMd,
            const Divider(height: 1),
            AppSpacing.vSm,
            Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Budget Limit Reminders',
                        style: AppTextStyles.bodyMedium,
                      ),
                      AppSpacing.vXxs,
                      Text(
                        'Alert when spending approaches a period limit',
                        style: AppTextStyles.captionMicro,
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: _remindersEnabled,
                  activeThumbColor: AppColors.accentPrimary,
                  onChanged: (value) {
                    setState(() => _remindersEnabled = value);
                  },
                ),
              ],
            ),
            if (_remindersEnabled) ...[
              AppSpacing.vXs,
              const Text('REMINDER THRESHOLD', style: AppTextStyles.eyebrow),
              AppSpacing.vXs,
              Wrap(
                spacing: AppSpacing.xs,
                children: [70, 80, 90].map((percent) {
                  final selected = _thresholdPercent == percent;
                  return ChoiceChip(
                    label: Text('$percent%'),
                    selected: selected,
                    onSelected: (_) {
                      setState(() => _thresholdPercent = percent);
                    },
                    selectedColor: AppColors.accentSoft,
                    backgroundColor: AppColors.bgSurfaceInset,
                    labelStyle: AppTextStyles.captionMicro.copyWith(
                      color: selected
                          ? AppColors.textAccent
                          : AppColors.textPrimary,
                      fontWeight: selected
                          ? AppFontWeights.semiBold
                          : AppFontWeights.medium,
                    ),
                    side: BorderSide(
                      color: selected
                          ? AppColors.accentPrimary
                          : AppColors.borderSubtle,
                    ),
                  );
                }).toList(),
              ),
            ],
            if (_errorMessage != null) ...[
              AppSpacing.vSm,
              Text(
                _errorMessage!,
                style: AppTextStyles.captionMicro.copyWith(
                  color: AppColors.statusDanger,
                ),
              ),
            ],
            AppSpacing.vLg,
            TipidoPrimaryButton(
              label: 'Save Budgets',
              onPressed: _save,
            ),
            AppSpacing.vSm,
            TipidoSecondaryButton(
              label: 'Clear All Budgets',
              onPressed: _clearAll,
            ),
          ],
        ),
      ),
    );
  }
}
