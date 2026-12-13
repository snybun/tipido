import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/tipido_primary_button.dart';
import '../../../core/widgets/tipido_text_field.dart';
import '../../budget/data/sample_budget_data.dart';
import '../models/expense_models.dart';
import '../utils/expense_validators.dart';
import 'expense_category_picker.dart';

Future<ExpenseDraft?> showExpenseFormSheet(
  BuildContext context, {
  required DateTime referenceDate,
  BudgetExpense? existingExpense,
}) {
  return showModalBottomSheet<ExpenseDraft>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.bgSurface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppRadius.xl),
      ),
    ),
    builder: (context) => _ExpenseFormSheetContent(
      referenceDate: referenceDate,
      existingExpense: existingExpense,
    ),
  );
}

class _ExpenseFormSheetContent extends StatefulWidget {
  const _ExpenseFormSheetContent({
    required this.referenceDate,
    this.existingExpense,
  });

  final DateTime referenceDate;
  final BudgetExpense? existingExpense;

  @override
  State<_ExpenseFormSheetContent> createState() =>
      _ExpenseFormSheetContentState();
}

class _ExpenseFormSheetContentState extends State<_ExpenseFormSheetContent> {
  late final TextEditingController _titleController;
  late final TextEditingController _amountController;
  late final TextEditingController _noteController;
  late ExpenseCategory _selectedCategory;
  late DateTime _selectedDate;
  String? _titleError;
  String? _amountError;
  String? _dateError;

  bool get _isEditing => widget.existingExpense != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingExpense;
    _titleController = TextEditingController(text: existing?.title ?? '');
    _amountController = TextEditingController(
      text: existing != null ? _formatAmount(existing.amount) : '',
    );
    _noteController = TextEditingController(text: existing?.note ?? '');
    _selectedCategory = existing?.category ?? ExpenseCategory.groceries;
    _selectedDate = _dateOnly(existing?.date ?? widget.referenceDate);
  }

  static DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  String _formatAmount(double amount) {
    return amount == amount.roundToDouble()
        ? amount.round().toString()
        : amount.toStringAsFixed(2);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickCustomDate() async {
    final today = _dateOnly(widget.referenceDate);
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate.isAfter(today) ? today : _selectedDate,
      firstDate: DateTime(today.year - 2, 1, 1),
      lastDate: today,
    );
    if (picked != null) {
      setState(() => _selectedDate = _dateOnly(picked));
    }
  }

  void _submit() {
    final validation = ExpenseValidators.validateAll(
      rawTitle: _titleController.text,
      rawAmount: _amountController.text,
      date: _selectedDate,
      referenceDate: widget.referenceDate,
    );

    if (!validation.isValid) {
      setState(() {
        _titleError = validation.titleError;
        _amountError = validation.amountError;
        _dateError = validation.dateError;
      });
      return;
    }

    final parsedAmount = ExpenseValidators.parseAmount(_amountController.text)!;

    Navigator.of(context).pop(
      ExpenseDraft(
        title: _titleController.text.trim(),
        amount: parsedAmount,
        category: _selectedCategory,
        date: _selectedDate,
        note: _noteController.text.trim().isEmpty
            ? null
            : _noteController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final today = _dateOnly(widget.referenceDate);
    final yesterday = today.subtract(const Duration(days: 1));
    final isToday = _selectedDate == today;
    final isYesterday = _selectedDate == yesterday;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.lg,
        AppSpacing.xl,
        AppSpacing.xl + bottomInset,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.85,
        ),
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
            Text(
              _isEditing ? 'Edit Expense' : 'Add Expense',
              style: AppTextStyles.heading3,
            ),
            AppSpacing.vXxs,
            const Text(
              'Recorded expenses sync automatically with your daily, weekly, and monthly budgets.',
              style: AppTextStyles.bodySmall,
            ),
            AppSpacing.vMd,
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TipidoTextField(
                      controller: _titleController,
                      label: 'Product or expense name',
                      hintText: 'e.g. 1L Milk or Grocery Run',
                      errorText: _titleError,
                      textInputAction: TextInputAction.next,
                      onChanged: (_) {
                        if (_titleError != null) {
                          setState(() => _titleError = null);
                        }
                      },
                    ),
                    AppSpacing.vSm,
                    TipidoTextField(
                      controller: _amountController,
                      label: 'Price (₱)',
                      hintText: 'e.g. 185',
                      errorText: _amountError,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      textInputAction: TextInputAction.next,
                      onChanged: (_) {
                        if (_amountError != null) {
                          setState(() => _amountError = null);
                        }
                      },
                    ),
                    AppSpacing.vMd,
                    ExpenseCategoryPicker(
                      selectedCategory: _selectedCategory,
                      onSelected: (category) {
                        setState(() => _selectedCategory = category);
                      },
                    ),
                    AppSpacing.vMd,
                    const Text('TRANSACTION DATE', style: AppTextStyles.eyebrow),
                    AppSpacing.vXs,
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: [
                        ChoiceChip(
                          label: const Text('Today'),
                          selected: isToday,
                          onSelected: (_) =>
                              setState(() => _selectedDate = today),
                          selectedColor: AppColors.accentSoft,
                          backgroundColor: AppColors.bgSurfaceInset,
                          side: BorderSide(
                            color: isToday
                                ? AppColors.accentPrimary
                                : AppColors.borderSubtle,
                          ),
                        ),
                        ChoiceChip(
                          label: const Text('Yesterday'),
                          selected: isYesterday,
                          onSelected: (_) =>
                              setState(() => _selectedDate = yesterday),
                          selectedColor: AppColors.accentSoft,
                          backgroundColor: AppColors.bgSurfaceInset,
                          side: BorderSide(
                            color: isYesterday
                                ? AppColors.accentPrimary
                                : AppColors.borderSubtle,
                          ),
                        ),
                        ActionChip(
                          avatar: const Icon(
                            Icons.calendar_today_outlined,
                            size: 15,
                          ),
                          label: Text(
                            !isToday && !isYesterday
                                ? '${SampleBudgetData.monthShortName(_selectedDate.month)} ${_selectedDate.day}, ${_selectedDate.year}'
                                : 'Pick date',
                          ),
                          onPressed: _pickCustomDate,
                          backgroundColor: !isToday && !isYesterday
                              ? AppColors.accentSoft
                              : AppColors.bgSurfaceInset,
                          side: BorderSide(
                            color: !isToday && !isYesterday
                                ? AppColors.accentPrimary
                                : AppColors.borderSubtle,
                          ),
                        ),
                      ],
                    ),
                    if (_dateError != null) ...[
                      AppSpacing.vXs,
                      Text(
                        _dateError!,
                        style: AppTextStyles.captionMicro.copyWith(
                          color: AppColors.statusDanger,
                        ),
                      ),
                    ],
                    AppSpacing.vSm,
                    TipidoTextField(
                      controller: _noteController,
                      label: 'Note (optional)',
                      hintText: 'e.g. Store B or brand detail',
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _submit(),
                    ),
                  ],
                ),
              ),
            ),
            AppSpacing.vMd,
            TipidoPrimaryButton(
              label: _isEditing ? 'Save Changes' : 'Save Expense',
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
