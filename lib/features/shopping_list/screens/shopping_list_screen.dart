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
import '../../home/widgets/dashboard_states.dart';
import '../state/shopping_list_store.dart';
import '../widgets/add_shopping_item_sheet.dart';
import '../widgets/shopping_item_card.dart';

class ShoppingListScreen extends StatefulWidget {
  const ShoppingListScreen({
    super.key,
    this.store,
  });

  final ShoppingListStore? store;

  @override
  State<ShoppingListScreen> createState() => _ShoppingListScreenState();
}

class _ShoppingListScreenState extends State<ShoppingListScreen> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  ShoppingListStore? _localStore;

  @override
  void dispose() {
    _localStore?.dispose();
    super.dispose();
  }

  ShoppingListStore _resolveStore(BuildContext context) {
    if (widget.store != null) {
      return widget.store!;
    }
    final scoped = ShoppingListStoreScope.maybeOf(context);
    if (scoped != null) {
      return scoped;
    }
    return _localStore ??= ShoppingListStore();
  }

  @override
  Widget build(BuildContext context) {
    final store = _resolveStore(context);
    final canPop = Navigator.of(context).canPop();

    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final items = store.items;
        final toBuyItems = store.unpurchasedItems;
        final purchasedItems = store.purchasedItems;

        return Scaffold(
          key: _scaffoldKey,
          backgroundColor: AppColors.bgPrimary,
          drawer: const TipidoNavigationDrawer(
            currentRoute: AppRoutes.shoppingList,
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
                        'Shopping List',
                        style: AppTextStyles.heading3,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    TipidoIconButton(
                      tooltip: 'Add product to list',
                      icon: const Icon(
                        Icons.add_rounded,
                        size: 22,
                        color: AppColors.textPrimary,
                      ),
                      onPressed: () => showAddShoppingItemSheet(
                        context,
                        store: store,
                      ),
                    ),
                  ],
                ),
                AppSpacing.vMd,
                if (items.isEmpty)
                  DashboardEmptyState(
                    title: 'Your shopping list is empty',
                    message:
                        'Add products from Explore or tap Add Product to start planning your purchases.',
                    actionLabel: 'Add Product',
                    onActionPressed: () => showAddShoppingItemSheet(
                      context,
                      store: store,
                    ),
                    icon: Icons.shopping_cart_outlined,
                  )
                else ...[
                  SectionHeader(
                    title: 'To Buy (${toBuyItems.length})',
                    actionLabel: 'Browse Explore',
                    onActionPressed: () {
                      Navigator.of(context).pushNamed(AppRoutes.explore);
                    },
                  ),
                  AppSpacing.vSm,
                  if (toBuyItems.isEmpty)
                    const DashboardEmptyState(
                      title: 'All items purchased',
                      message:
                          'Everything on your shopping list has been marked as purchased.',
                      icon: Icons.check_circle_outline_rounded,
                    )
                  else
                    for (final item in toBuyItems) ...[
                      ShoppingItemCard(
                        item: item,
                        onRemove: () => store.removeItem(item.id),
                        onIncrement: () => store.incrementQuantity(item.id),
                        onDecrement: () => store.decrementQuantity(item.id),
                        onTogglePurchased: () => store.togglePurchased(item.id),
                      ),
                      AppSpacing.vSm,
                    ],
                  if (purchasedItems.isNotEmpty) ...[
                    AppSpacing.vMd,
                    SectionHeader(
                      title: 'Purchased (${purchasedItems.length})',
                      actionLabel: 'Clear purchased',
                      onActionPressed: store.removePurchased,
                    ),
                    AppSpacing.vSm,
                    for (final item in purchasedItems) ...[
                      ShoppingItemCard(
                        item: item,
                        onRemove: () => store.removeItem(item.id),
                        onIncrement: () => store.incrementQuantity(item.id),
                        onDecrement: () => store.decrementQuantity(item.id),
                        onTogglePurchased: () => store.togglePurchased(item.id),
                      ),
                      AppSpacing.vSm,
                    ],
                  ],
                  AppSpacing.vMd,
                  TipidoPrimaryButton(
                    label: 'Add Product',
                    onPressed: () => showAddShoppingItemSheet(
                      context,
                      store: store,
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
