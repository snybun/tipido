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
import '../../home/widgets/dashboard_states.dart';
import '../models/notification_models.dart';
import '../state/notification_store.dart';
import '../widgets/notification_card.dart';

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
  NotificationType? _typeFilter;

  @override
  void dispose() {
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

  void _handleAction(AppNotification item) {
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
        final visible = store.filtered(typeFilter: _typeFilter);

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
                      onPressed: () {},
                    ),
                  ],
                ),
                AppSpacing.vMd,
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
                    title: _typeFilter == NotificationType.priceChange
                        ? 'No live price alerts yet'
                        : 'No notifications',
                    message: _emptyMessageForFilter(_typeFilter),
                    actionLabel: _typeFilter != null ? 'Show all' : null,
                    onActionPressed: _typeFilter != null
                        ? () => setState(() => _typeFilter = null)
                        : null,
                    icon: Icons.notifications_none_rounded,
                  )
                else
                  for (final notification in visible) ...[
                    NotificationCard(
                      notification: notification,
                      referenceDate: store.referenceDate,
                      onDismiss: () => store.dismissNotification(notification.id),
                      onAction: notification.actionRoute != null
                          ? () => _handleAction(notification)
                          : null,
                    ),
                    AppSpacing.vSm,
                  ],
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
