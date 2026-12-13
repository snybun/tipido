import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/hamburger_menu_button.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/tipido_navigation_drawer.dart';
import '../../../core/widgets/tipido_primary_button.dart';
import '../../../core/widgets/tipido_secondary_button.dart';
import '../../budget/data/sample_budget_data.dart';
import '../../budget/models/budget_models.dart';
import '../../budget/state/budget_store.dart';
import '../../budget/utils/budget_calculator.dart';
import '../../home/widgets/dashboard_states.dart';
import '../models/expense_models.dart';
import '../utils/expense_calculator.dart';
import '../widgets/budget_sync_card.dart';
import '../widgets/expense_category_summary_card.dart';
import '../widgets/expense_form_sheet.dart';
import '../widgets/expense_history_tile.dart';
import '../widgets/spending_overview_row.dart';

class ExpenseTrackerScreen extends StatefulWidget {
  const ExpenseTrackerScreen({
    super.key,
    this.store,
  });

  final BudgetStore? store;

  @override
  State<ExpenseTrackerScreen> createState() => _ExpenseTrackerScreenState();
}

class _ExpenseTrackerScreenState extends State<ExpenseTrackerScreen> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  BudgetStore? _localStore;
  ExpenseCategory? _selectedCategory;

  @override
  void dispose() {
    _localStore?.dispose();
    super.dispose();
  }

  BudgetStore _resolveStore(BuildContext context) {
    if (widget.store != null) {
      return widget.store!;
    }
    final scoped = BudgetStoreScope.maybeOf(context);
    if (scoped != null) {
      return scoped;
    }
    return _localStore ??= BudgetStore();
  }

  Future<void> _openAddExpense(BudgetStore store) async {
    final draft = await showExpenseFormSheet(
      context,
      referenceDate: store.referenceDate,
    );
    if (draft == null || !mounted) {
      return;
    }
    store.addExpense(
      title: draft.title,
      amount: draft.amount,
      category: draft.category,
      date: draft.date,
      note: draft.note,
    );
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Recorded ${draft.title} (${SampleBudgetData.formatPeso(draft.amount)})',
          ),
        ),
      );
  }

  Future<void> _openEditExpense(
    BudgetStore store,
    BudgetExpense expense,
  ) async {
    final draft = await showExpenseFormSheet(
      context,
      referenceDate: store.referenceDate,
      existingExpense: expense,
    );
    if (draft == null || !mounted) {
      return;
    }
    final updated = store.updateExpense(
      id: expense.id,
      title: draft.title,
      amount: draft.amount,
      category: draft.category,
      date: draft.date,
      note: draft.note,
    );
    if (updated) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              'Updated ${draft.title} (${SampleBudgetData.formatPeso(draft.amount)})',
            ),
          ),
        );
    }
  }

  void _deleteExpense(BudgetStore store, BudgetExpense expense) {
    store.removeExpense(expense.id);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Deleted ${expense.title}'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => store.restoreExpense(expense),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final store = _resolveStore(context);
    final canPop = Navigator.of(context).canPop();

    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final expenses = store.expenses;
        final filteredExpenses = ExpenseCalculator.filterExpenses(
          expenses: expenses,
          referenceDate: store.referenceDate,
          categoryFilter: _selectedCategory,
        );
        final metrics = ExpenseCalculator.summarizeMetrics(
          allExpenses: expenses,
          filteredExpenses: filteredExpenses,
          referenceDate: store.referenceDate,
        );
        final groupedExpenses = ExpenseCalculator.groupExpensesByDate(
          filteredExpenses,
          store.referenceDate,
        );
        final dailyBudgetSummary = BudgetCalculator.summarizePeriod(
          plan: store.plan,
          expenses: expenses,
          period: BudgetPeriod.daily,
          referenceDate: store.referenceDate,
        );
        final monthlyBudgetSummary = BudgetCalculator.summarizePeriod(
          plan: store.plan,
          expenses: expenses,
          period: BudgetPeriod.monthly,
          referenceDate: store.referenceDate,
        );

        return Scaffold(
          key: _scaffoldKey,
          backgroundColor: AppColors.bgPrimary,
          drawer: const TipidoNavigationDrawer(currentRoute: AppRoutes.expenses),
          body: SafeArea(
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.lg,
                AppSpacing.xl,
                AppSpacing.xxl,
              ),
              children: [
                Row(
                  children: [
                    HamburgerMenuButton(
                      onPressed: () => _scaffoldKey.currentState?.openDrawer(),
                    ),
                    if (canPop) ...[
                      AppSpacing.hXs,
                      TipidoIconButton(
                        tooltip: 'Back',
                        icon: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          size: 18,
                        ),
                        onPressed: () => Navigator.of(context).maybePop(),
                      ),
                    ],
                    const Expanded(
                      child: Text(
                        'Expense Tracker',
                        style: AppTextStyles.heading3,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    TipidoIconButton(
                      tooltip: 'Add expense',
                      icon: const Icon(
                        Icons.add_rounded,
                        size: 22,
                        color: AppColors.textPrimary,
                      ),
                      onPressed: () => _openAddExpense(store),
                    ),
                  ],
                ),
                AppSpacing.vMd,
                SpendingOverviewRow(
                  dailyTotal: metrics.dailyTotal,
                  dailyCount: metrics.dailyCount,
                  monthlyTotal: metrics.monthlyTotal,
                  monthlyCount: metrics.monthlyCount,
                ),
                AppSpacing.vSm,
                BudgetSyncCard(
                  dailySummary: dailyBudgetSummary,
                  monthlySummary: monthlyBudgetSummary,
                  onOpenBudget: () {
                    Navigator.of(context).pushNamed(AppRoutes.budget);
                  },
                ),
                AppSpacing.vSm,
                ExpenseCategorySummaryCard(
                  categories: metrics.categorySummaries,
                  filterLabel: _selectedCategory?.label ?? 'All Time',
                  selectedCategory: _selectedCategory,
                  onSelectCategory: (category) {
                    setState(() => _selectedCategory = category);
                  },
                ),
                AppSpacing.vMd,
                TipidoPrimaryButton(
                  label: 'Record New Expense',
                  onPressed: () => _openAddExpense(store),
                ),
                AppSpacing.vLg,
                SectionHeader(
                  title: 'Expense History (${filteredExpenses.length})',
                  actionLabel:
                      _selectedCategory != null ? 'Clear filter' : null,
                  onActionPressed: _selectedCategory != null
                      ? () => setState(() => _selectedCategory = null)
                      : null,
                ),
                AppSpacing.vSm,
                if (filteredExpenses.isEmpty)
                  DashboardEmptyState(
                    title: 'No expenses recorded yet',
                    message:
                        'Add your first purchase to start tracking daily and monthly spending.',
                    actionLabel: 'Record New Expense',
                    onActionPressed: () => _openAddExpense(store),
                    icon: Icons.receipt_long_outlined,
                  )
                else
                  for (final group in groupedExpenses) ...[
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            group.label,
                            style: AppTextStyles.eyebrow,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        AppSpacing.hXs,
                        Text(
                          SampleBudgetData.formatPeso(group.dayTotal),
                          style: AppTextStyles.captionMicro.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: AppFontWeights.semiBold,
                          ),
                        ),
                      ],
                    ),
                    AppSpacing.vXs,
                    for (final expense in group.expenses) ...[
                      ExpenseHistoryTile(
                        expense: expense,
                        referenceDate: store.referenceDate,
                        onEdit: () => _openEditExpense(store, expense),
                        onDelete: () => _deleteExpense(store, expense),
                      ),
                      AppSpacing.vSm,
                    ],
                    AppSpacing.vXs,
                  ],
              ],
            ),
          ),
        );
      },
    );
  }
}
