import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/tipido_primary_button.dart';
import '../../../core/widgets/tipido_text_field.dart';
import '../models/budget_models.dart';

class AddExpenseResult {
  const AddExpenseResult({
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
  });

  final String title;
  final double amount;
  final ExpenseCategory category;
  final DateTime date;
}

Future<AddExpenseResult?> showAddExpenseSheet(
  BuildContext context, {
  required DateTime referenceDate,
}) {
  return showModalBottomSheet<AddExpenseResult>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.bgSurface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppRadius.cardValue),
      ),
    ),
    builder: (context) => _AddExpenseSheetContent(referenceDate: referenceDate),
  );
}

class _AddExpenseSheetContent extends StatefulWidget {
  const _AddExpenseSheetContent({required this.referenceDate});

  final DateTime referenceDate;

  @override
  State<_AddExpenseSheetContent> createState() =>
      _AddExpenseSheetContentState();
}

class _AddExpenseSheetContentState extends State<_AddExpenseSheetContent> {
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  ExpenseCategory _selectedCategory = ExpenseCategory.groceries;
  String? _errorMessage;

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _submit() {
    final title = _titleController.text.trim();
    final rawAmount = _amountController.text.trim().replaceAll(',', '');
    final parsedAmount = double.tryParse(rawAmount);

    if (title.isEmpty) {
      setState(() => _errorMessage = 'Enter an expense title.');
      return;
    }
    if (parsedAmount == null || parsedAmount <= 0) {
      setState(() => _errorMessage = 'Enter a valid amount greater than 0.');
      return;
    }

    Navigator.of(context).pop(
      AddExpenseResult(
        title: title,
        amount: parsedAmount,
        category: _selectedCategory,
        date: widget.referenceDate,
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
            const Text('Record Expense', style: AppTextStyles.heading3),
            AppSpacing.vXxs,
            const Text(
              'New expenses immediately recalculate your daily, weekly, and monthly balances.',
              style: AppTextStyles.bodySmall,
            ),
            AppSpacing.vMd,
            TipidoTextField(
              controller: _titleController,
              labelText: 'Expense title',
              hintText: 'e.g. Fresh Milk 1L or Lunch',
              textInputAction: TextInputAction.next,
            ),
            AppSpacing.vSm,
            TipidoTextField(
              controller: _amountController,
              labelText: 'Amount (₱)',
              hintText: 'e.g. 250',
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
            ),
            AppSpacing.vMd,
            const Text('CATEGORY', style: AppTextStyles.eyebrow),
            AppSpacing.vXs,
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: ExpenseCategory.values.map((category) {
                final isSelected = category == _selectedCategory;
                return ChoiceChip(
                  label: Text(category.label),
                  selected: isSelected,
                  onSelected: (_) {
                    setState(() => _selectedCategory = category);
                  },
                  selectedColor: AppColors.accentSoft,
                  backgroundColor: AppColors.bgSurfaceInset,
                  labelStyle: AppTextStyles.captionMicro.copyWith(
                    color: isSelected
                        ? AppColors.textAccent
                        : AppColors.textPrimary,
                    fontWeight: isSelected
                        ? AppFontWeights.semiBold
                        : AppFontWeights.medium,
                  ),
                  side: BorderSide(
                    color: isSelected
                        ? AppColors.accentPrimary
                        : AppColors.borderSubtle,
                  ),
                );
              }).toList(),
            ),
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
              label: 'Save Expense',
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
