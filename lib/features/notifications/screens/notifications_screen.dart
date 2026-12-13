import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/hamburger_menu_button.dart';
import '../../../core/widgets/tipido_icon.dart';
import '../../../core/widgets/tipido_navigation_drawer.dart';
import '../../../core/widgets/tipido_secondary_button.dart';
import '../../budget/state/budget_store.dart';
import '../../home/widgets/dashboard_states.dart';
import '../../shopping_list/state/shopping_list_store.dart';
import '../models/notification_models.dart';
import '../services/notification_service.dart';
import '../state/notification_store.dart';
import '../widgets/notification_card.dart';
import '../widgets/notification_preferences_sheet.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({
    super.key,
    this.store,
  });

  final NotificationStore? store;

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  NotificationStore? _localStore;
  BudgetStore? _subscribedBudgetStore;
  ShoppingListStore? _subscribedShoppingStore;
  NotificationStore? _activeNotificationStore;
  NotificationType? _typeFilter;
  bool _unreadOnly = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final notificationStore = _resolveStore(context);
    final budgetStore = BudgetStoreScope.maybeOf(context);
    final shoppingStore = ShoppingListStoreScope.maybeOf(context);

    if (_subscribedBudgetStore != budgetStore) {
      _subscribedBudgetStore?.removeListener(_syncAppNotifications);
      _subscribedBudgetStore = budgetStore;
      _subscribedBudgetStore?.addListener(_syncAppNotifications);
    }
    if (_subscribedShoppingStore != shoppingStore) {
      _subscribedShoppingStore?.removeListener(_syncAppNotifications);
      _subscribedShoppingStore = shoppingStore;
      _subscribedShoppingStore?.addListener(_syncAppNotifications);
    }
    _activeNotificationStore = notificationStore;
    _syncAppNotifications(notify: false);
  }

  void _syncAppNotifications({bool notify = true}) {
    final notificationStore = _activeNotificationStore;
    final budgetStore = _subscribedBudgetStore;
    final shoppingStore = _subscribedShoppingStore;
    if (notificationStore == null) {
      return;
    }
    if (budgetStore != null && shoppingStore != null) {
      notificationStore.syncFromAppState(
        budgetStore: budgetStore,
        shoppingListStore: shoppingStore,
        notify: notify,
      );
    } else if (budgetStore != null) {
      notificationStore.syncBudgetNotifications(budgetStore, notify: notify);
    }
  }

  @override
  void dispose() {
    _subscribedBudgetStore?.removeListener(_syncAppNotifications);
    _subscribedShoppingStore?.removeListener(_syncAppNotifications);
    _localStore?.dispose();
    super.dispose();
  }

  NotificationStore _resolveStore(BuildContext context) {
    if (widget.store != null) {
      return widget.store!;
    }
    final scoped = NotificationStoreScope.maybeOf(context);
    if (scoped != null) {
      return scoped;
    }
    return _localStore ??= NotificationStore();
  }

  Future<void> _openPreferences(NotificationStore store) async {
    final updated = await showNotificationPreferencesSheet(
      context,
      currentPreferences: store.preferences,
    );
    if (updated != null) {
      store.updatePreferences(updated);
    }
  }

  void _handleAction(NotificationStore store, AppNotification item) {
    store.markAsRead(item.id);
    if (item.actionRoute == null) {
      return;
    }
    Navigator.of(context).pushNamed(
      item.actionRoute!,
      arguments: item.actionArgument,
    );
  }

  String _emptyMessageForFilter(NotificationType? filter) {
    if (filter == NotificationType.priceChange) {
      return 'No live price change updates yet. Real price alerts will appear here once updated store price data is received.';
    }
    if (filter != null) {
      return 'No ${filter.label.toLowerCase()} notifications right now.';
    }
    return 'You are all caught up. Budget, spending, shopping, and price updates will appear here when triggered by real app events.';
  }

  @override
  Widget build(BuildContext context) {
    final store = _resolveStore(context);
    final canPop = Navigator.of(context).canPop();

    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final unreadCount = store.unreadCount;
        final visible = store.filtered(
          typeFilter: _typeFilter,
          unreadOnly: _unreadOnly,
        );

        return Scaffold(
          key: _scaffoldKey,
          backgroundColor: AppColors.bgPrimary,
          drawer: const TipidoNavigationDrawer(
            currentRoute: AppRoutes.notifications,
          ),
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
                        'Notifications',
                        style: AppTextStyles.heading3,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    TipidoIconButton(
                      tooltip: 'Notification preferences',
                      icon: const TipidoIcon(
                        AppAssets.iconSettings,
                        size: 20,
                        color: AppColors.textPrimary,
                      ),
                      onPressed: () => _openPreferences(store),
                    ),
                  ],
                ),
                AppSpacing.vMd,
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: [
                    Text(
                      unreadCount == 0
                          ? 'All caught up'
                          : '$unreadCount Unread ${unreadCount == 1 ? 'Notification' : 'Notifications'}',
                      style: AppTextStyles.heading3,
                    ),
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xxs,
                      children: [
                        GestureDetector(
                          onTap: () =>
                              setState(() => _unreadOnly = !_unreadOnly),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: _unreadOnly
                                  ? AppColors.accentSoft
                                  : AppColors.bgSurfaceInset,
                              borderRadius: AppRadius.full,
                              border: Border.all(
                                color: _unreadOnly
                                    ? AppColors.accentPrimary
                                    : AppColors.borderSubtle,
                              ),
                            ),
                            child: Text(
                              'Unread',
                              style: AppTextStyles.captionMicro.copyWith(
                                color: _unreadOnly
                                    ? AppColors.textAccent
                                    : AppColors.textSecondary,
                                fontWeight: AppFontWeights.semiBold,
                              ),
                            ),
                          ),
                        ),
                        if (unreadCount > 0)
                          GestureDetector(
                            onTap: store.markAllAsRead,
                            child: Text(
                              'Mark all read',
                              style: AppTextStyles.captionMicro.copyWith(
                                color: AppColors.textAccent,
                                fontWeight: AppFontWeights.semiBold,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
                AppSpacing.vSm,
                SizedBox(
                  height: 36,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    clipBehavior: Clip.none,
                    children: [
                      _TypeFilterPill(
                        label: 'All',
                        selected: _typeFilter == null,
                        onTap: () => setState(() => _typeFilter = null),
                      ),
                      for (final type in NotificationType.values) ...[
                        AppSpacing.hXs,
                        _TypeFilterPill(
                          label: type.label,
                          selected: _typeFilter == type,
                          onTap: () => setState(() => _typeFilter = type),
                        ),
                      ],
                    ],
                  ),
                ),
                AppSpacing.vMd,
                if (visible.isEmpty)
                  DashboardEmptyState(
                    title: _unreadOnly
                        ? 'No unread notifications'
                        : _typeFilter == NotificationType.priceChange
                            ? 'No live price alerts yet'
                            : 'No notifications',
                    message: _unreadOnly
                        ? 'Every notification in this filter has been marked as read.'
                        : _emptyMessageForFilter(_typeFilter),
                    actionLabel:
                        (_typeFilter != null || _unreadOnly) ? 'Show all' : null,
                    onActionPressed: (_typeFilter != null || _unreadOnly)
                        ? () => setState(() {
                              _typeFilter = null;
                              _unreadOnly = false;
                            })
                        : null,
                    icon: Icons.notifications_none_rounded,
                  )
                else
                  for (final notification in visible) ...[
                    NotificationCard(
                      notification: notification,
                      referenceDate: store.referenceDate,
                      onTap: () => store.markAsRead(notification.id),
                      onToggleRead: () => store.toggleRead(notification.id),
                      onDismiss: () => store.dismissNotification(notification.id),
                      onAction: notification.actionRoute != null
                          ? () => _handleAction(store, notification)
                          : null,
                    ),
                    AppSpacing.vSm,
                  ],
                AppSpacing.vMd,
                Text(
                  LocalNotificationService(store: store).pushStatusMessage,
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

class _TypeFilterPill extends StatelessWidget {
  const _TypeFilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: selected ? AppColors.accentPrimary : AppColors.bgSurface,
          borderRadius: AppRadius.full,
          border: Border.all(
            color: selected ? AppColors.accentPrimary : AppColors.borderSubtle,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: AppTextStyles.captionMicro.copyWith(
            color: selected ? AppColors.textOnAccent : AppColors.textPrimary,
            fontWeight:
                selected ? AppFontWeights.semiBold : AppFontWeights.medium,
          ),
        ),
      ),
    );
  }
}
