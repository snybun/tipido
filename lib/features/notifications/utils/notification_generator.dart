import '../../../core/constants/app_routes.dart';
import '../../budget/data/sample_budget_data.dart';
import '../../budget/models/budget_models.dart';
import '../../budget/utils/budget_calculator.dart';
import '../../shopping_list/models/shopping_list_models.dart';
import '../../shopping_list/utils/shopping_list_calculator.dart';
import '../models/notification_models.dart';

/// Builds grounded, deduplicated notifications from actual app state.
/// Never generates fake price alerts or redundant notifications.
class NotificationGenerator {
  NotificationGenerator._();

  static const String budgetLimitPrefix = 'budget-limit:';
  static const String spendingPrefix = 'spending:';
  static const String shoppingPrefix = 'shopping:';

  static List<AppNotification> buildBudgetLimitReminders({
    required BudgetPlan plan,
    required List<BudgetExpense> expenses,
    required DateTime referenceDate,
  }) {
    if (!plan.remindersEnabled || !plan.hasAnyBudget) {
      return const [];
    }

    final results = <AppNotification>[];

    for (final period in BudgetPeriod.values) {
      final summary = BudgetCalculator.summarizePeriod(
        plan: plan,
        expenses: expenses,
        period: period,
        referenceDate: referenceDate,
      );
      if (!summary.hasBudget) {
        continue;
      }

      if (summary.status == BudgetLimitStatus.overBudget) {
        results.add(
          AppNotification(
            id: 'notif-budget-${period.name}-over',
            dedupeKey: '$budgetLimitPrefix${period.name}:over',
            type: NotificationType.budgetLimit,
            severity: NotificationSeverity.alert,
            title: '${period.label} budget limit exceeded',
            message:
                'Spent ${SampleBudgetData.formatPeso(summary.totalExpenses)} — '
                '${SampleBudgetData.formatPeso(summary.overBudgetAmount)} over your '
                '${SampleBudgetData.formatPeso(summary.limit!)} ${period.label.toLowerCase()} limit.',
            createdAt: referenceDate,
            actionLabel: 'Review Budget',
            actionRoute: AppRoutes.budget,
          ),
        );
      } else if (summary.status == BudgetLimitStatus.nearLimit) {
        final remaining = summary.remainingBalance ?? 0;
        results.add(
          AppNotification(
            id: 'notif-budget-${period.name}-near',
            dedupeKey: '$budgetLimitPrefix${period.name}:near',
            type: NotificationType.budgetLimit,
            severity: NotificationSeverity.warning,
            title: 'Approaching ${period.label.toLowerCase()} budget limit',
            message:
                '${summary.usedPercent}% of your ${SampleBudgetData.formatPeso(summary.limit!)} '
                'limit used (${SampleBudgetData.formatPeso(remaining)} left).',
            createdAt: referenceDate,
            actionLabel: 'Open Budget',
            actionRoute: AppRoutes.budget,
          ),
        );
      }
    }

    return results;
  }

  static List<AppNotification> buildSpendingReminders({
    required BudgetPlan plan,
    required List<BudgetExpense> expenses,
    required DateTime referenceDate,
  }) {
    final daily = BudgetCalculator.summarizePeriod(
      plan: plan,
      expenses: expenses,
      period: BudgetPeriod.daily,
      referenceDate: referenceDate,
    );

    if (daily.expenseCount > 0 && daily.totalExpenses > 0) {
      final budgetDetail = daily.hasBudget
          ? (daily.isOverBudget
              ? ' (${SampleBudgetData.formatPeso(daily.overBudgetAmount)} over daily budget)'
              : ' (${SampleBudgetData.formatPeso(daily.remainingBalance ?? 0)} left today)')
          : '';
      return [
        AppNotification(
          id: 'notif-spending-daily',
          dedupeKey: '${spendingPrefix}daily',
          type: NotificationType.spendingReminder,
          severity: NotificationSeverity.info,
          title: "Today's spending summary",
          message:
              'You recorded ${SampleBudgetData.formatPeso(daily.totalExpenses)} '
              'across ${daily.expenseCount} ${daily.expenseCount == 1 ? 'expense' : 'expenses'} today$budgetDetail.',
          createdAt: referenceDate,
          actionLabel: 'View Expenses',
          actionRoute: AppRoutes.expenses,
        ),
      ];
    }

    final monthly = BudgetCalculator.summarizePeriod(
      plan: plan,
      expenses: expenses,
      period: BudgetPeriod.monthly,
      referenceDate: referenceDate,
    );

    if (monthly.expenseCount > 0 && monthly.totalExpenses > 0) {
      return [
        AppNotification(
          id: 'notif-spending-monthly',
          dedupeKey: '${spendingPrefix}monthly',
          type: NotificationType.spendingReminder,
          severity: NotificationSeverity.info,
          title: 'Monthly spending check-in',
          message:
              'Monthly spending stands at ${SampleBudgetData.formatPeso(monthly.totalExpenses)} '
              'across ${monthly.expenseCount} recorded ${monthly.expenseCount == 1 ? 'expense' : 'expenses'}.',
          createdAt: referenceDate,
          actionLabel: 'View Expenses',
          actionRoute: AppRoutes.expenses,
        ),
      ];
    }

    return const [];
  }

  static List<AppNotification> buildShoppingListReminders({
    required List<ShoppingListItem> items,
    required BudgetPlan plan,
    required List<BudgetExpense> expenses,
    required DateTime referenceDate,
  }) {
    final totals = ShoppingListCalculator.calculateTotals(items);
    if (totals.unpurchasedCount == 0) {
      return const [];
    }

    final checkPeriod = plan.monthlyLimit != null
        ? BudgetPeriod.monthly
        : (plan.weeklyLimit != null
            ? BudgetPeriod.weekly
            : BudgetPeriod.daily);
    final budgetSummary = BudgetCalculator.summarizePeriod(
      plan: plan,
      expenses: expenses,
      period: checkPeriod,
      referenceDate: referenceDate,
    );
    final comparison = ShoppingListCalculator.compareWithBudget(
      totals: totals,
      budgetSummary: budgetSummary,
    );

    final itemText =
        '${totals.unpurchasedCount} ${totals.unpurchasedCount == 1 ? 'item' : 'items'}';
    final costText = totals.estimatedUnpurchasedCost > 0
        ? ' (Est. ${SampleBudgetData.formatPeso(totals.estimatedUnpurchasedCost)})'
        : '';
    final budgetWarning = comparison.exceedsBudget
        ? ' Planned total exceeds remaining ${checkPeriod.label.toLowerCase()} budget by '
            '${SampleBudgetData.formatPeso(comparison.shortfallAmount)}.'
        : '';

    return [
      AppNotification(
        id: 'notif-shopping-pending',
        dedupeKey: '${shoppingPrefix}pending',
        type: NotificationType.shoppingList,
        severity: comparison.exceedsBudget
            ? NotificationSeverity.warning
            : NotificationSeverity.info,
        title: comparison.exceedsBudget
            ? 'Shopping list exceeds budget'
            : 'Shopping list reminder',
        message: 'You still have $itemText left to buy$costText.$budgetWarning',
        createdAt: referenceDate,
        actionLabel: 'Open Shopping List',
        actionRoute: AppRoutes.shoppingList,
      ),
    ];
  }

  /// Creates a price change alert ONLY from an actual verified [PriceUpdateEvent].
  static AppNotification? buildPriceChangeNotification(
    PriceUpdateEvent event,
  ) {
    if (!event.hasMeaningfulChange) {
      return null;
    }

    final direction = event.isPriceDrop ? 'dropped' : 'increased';
    final diffText = SampleBudgetData.formatPeso(event.difference);
    final oldText = SampleBudgetData.formatPeso(event.previousPrice);
    final newText = SampleBudgetData.formatPeso(event.newPrice);

    return AppNotification(
      id: 'notif-price-${event.productId}-${event.updatedAt.millisecondsSinceEpoch}',
      dedupeKey:
          'price-change:${event.productId}:${event.storeName}:${event.newPrice.round()}',
      type: NotificationType.priceChange,
      severity: event.isPriceDrop
          ? NotificationSeverity.info
          : NotificationSeverity.warning,
      title: '${event.productName} price $direction',
      message:
          '${event.storeName} updated from $oldText to $newText (${event.isPriceDrop ? 'save' : '+'} $diffText).',
      createdAt: event.updatedAt,
      actionLabel: 'Compare Prices',
      actionRoute: AppRoutes.compare,
      actionArgument: event.productId,
    );
  }
}
