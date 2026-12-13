import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/hamburger_menu_button.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/tipido_icon.dart';
import '../../../core/widgets/tipido_navigation_drawer.dart';
import '../../../core/widgets/tipido_primary_button.dart';
import '../../../core/widgets/tipido_secondary_button.dart';
import '../../home/widgets/dashboard_states.dart';
import '../models/budget_models.dart';
import '../state/budget_store.dart';
import '../utils/budget_calculator.dart';
import '../widgets/add_expense_sheet.dart';
import '../widgets/budget_editor_sheet.dart';
import '../widgets/budget_overview_card.dart';
import '../widgets/budget_reminder_banner.dart';
import '../widgets/budget_summary_card.dart';
import '../widgets/period_selector_bar.dart';
import '../widgets/recent_expenses_card.dart';
import '../widgets/spending_history_card.dart';
import '../widgets/spending_progress_bar.dart';

class BudgetScreen extends StatefulWidget {
  const BudgetScreen({
    super.key,
    this.store,
    this.initialPeriod = BudgetPeriod.monthly,
  });

  final BudgetStore? store;
  final BudgetPeriod initialPeriod;

  @override
  State<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends State<BudgetScreen> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  BudgetStore? _localStore;
  late BudgetPeriod _selectedPeriod;

  @override
  void initState() {
    super.initState();
    _selectedPeriod = widget.initialPeriod;
  }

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

  Future<void> _openEditBudgets(BudgetStore store) async {
    final updated = await showBudgetEditorSheet(
      context,
      currentPlan: store.plan,
    );
    if (updated == null) {
      return;
    }
    store.updatePlan(updated);
  }

  Future<void> _openAddExpense(BudgetStore store) async {
    final result = await showAddExpenseSheet(
      context,
      referenceDate: store.referenceDate,
    );
    if (result == null) {
      return;
    }
    store.addExpense(
      title: result.title,
      amount: result.amount,
      category: result.category,
      date: result.date,
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = _resolveStore(context);
    final canPop = Navigator.of(context).canPop();

    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final periodExpenses = BudgetCalculator.filterExpensesForPeriod(
          store.expenses,
          _selectedPeriod,
          store.referenceDate,
        );
        final allSummaries = BudgetPeriod.values
            .map(
              (period) => BudgetCalculator.summarizePeriod(
                plan: store.plan,
                expenses: store.expenses,
                period: period,
                referenceDate: store.referenceDate,
              ),
            )
            .toList();
        final summary = allSummaries.firstWhere(
          (item) => item.period == _selectedPeriod,
        );
        final historyBars = BudgetCalculator.buildHistoryBarsForPeriod(
          store.expenses,
          _selectedPeriod,
          store.referenceDate,
        );
        final categories = BudgetCalculator.calculateCategoryBreakdown(
          periodExpenses,
        );
        final reminders = BudgetCalculator.evaluateReminders(
          plan: store.plan,
          summaries: allSummaries,
        );

        return Scaffold(
          key: _scaffoldKey,
          backgroundColor: AppColors.bgPrimary,
          drawer: const TipidoNavigationDrawer(currentRoute: AppRoutes.budget),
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
                        'My Budget',
                        style: AppTextStyles.heading3,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    TipidoIconButton(
                      tooltip: 'Edit budget settings',
                      icon: const TipidoIcon(
                        AppAssets.iconSettings,
                        size: 20,
                        color: AppColors.textPrimary,
                      ),
                      onPressed: () => _openEditBudgets(store),
                    ),
                  ],
                ),
                AppSpacing.vMd,
                PeriodSelectorBar(
                  selectedPeriod: _selectedPeriod,
                  onSelected: (period) {
                    setState(() => _selectedPeriod = period);
                  },
                ),
                AppSpacing.vMd,
                if (!store.plan.hasAnyBudget)
                  DashboardEmptyState(
                    title: 'No budget created yet',
                    message:
                        'Set a daily, weekly, or monthly spending limit to track remaining balance and receive limit reminders.',
                    actionLabel: 'Create Budget',
                    onActionPressed: () => _openEditBudgets(store),
                    icon: Icons.account_balance_wallet_outlined,
                  )
                else ...[
                  BudgetOverviewCard(
                    summary: summary,
                    progressSection: SpendingProgressBar(summary: summary),
                    onEditBudget: () => _openEditBudgets(store),
                  ),
                  AppSpacing.vSm,
                  BudgetReminderBanner(
                    reminders: reminders,
                    remindersEnabled: store.plan.remindersEnabled,
                    onConfigure: () => _openEditBudgets(store),
                  ),
                ],
                AppSpacing.vMd,
                SpendingHistoryCard(
                  period: _selectedPeriod,
                  bars: historyBars,
                  limit: summary.limit,
                ),
                AppSpacing.vMd,
                CategoryBreakdownCard(
                  period: _selectedPeriod,
                  categories: categories,
                ),
                AppSpacing.vMd,
                BudgetSummaryCard(
                  periodSummaries: allSummaries,
                  selectedPeriod: _selectedPeriod,
                  onSelectPeriod: (period) {
                    setState(() => _selectedPeriod = period);
                  },
                ),
                AppSpacing.vLg,
                SectionHeader(
                  title: 'Recent Transactions',
                  actionLabel: 'See all',
                  onActionPressed: () {
                    Navigator.of(context).pushNamed(AppRoutes.expenses);
                  },
                ),
                AppSpacing.vSm,
                RecentExpensesCard(
                  expenses: periodExpenses,
                  referenceDate: store.referenceDate,
                  onDelete: (expense) => store.removeExpense(expense.id),
                ),
                AppSpacing.vLg,
                TipidoPrimaryButton(
                  label: 'Add Expense',
                  onPressed: () => _openAddExpense(store),
                ),
                AppSpacing.vMd,
                const Text(
                  'Initial sample expenses are shown for preview — adding expenses or editing limits recalculates balances dynamically.',
                  style: AppTextStyles.captionMicro,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
