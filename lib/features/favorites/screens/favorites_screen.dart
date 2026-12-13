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
import '../../../core/widgets/tipido_text_field.dart';
import '../../home/widgets/dashboard_states.dart';
import '../data/sample_favorites_data.dart';
import '../models/favorite_product.dart';
import '../state/favorites_store.dart';
import '../widgets/favorite_product_card.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({
    super.key,
    this.store,
  });

  final FavoritesStore? store;

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  final _searchController = TextEditingController();
  FavoritesStore? _localStore;
  String? _selectedCategory;
  String _searchQuery = '';
  FavoriteSortOption _sortOption = FavoriteSortOption.recentlySaved;

  @override
  void dispose() {
    _searchController.dispose();
    _localStore?.dispose();
    super.dispose();
  }

  FavoritesStore _resolveStore(BuildContext context) {
    if (widget.store != null) {
      return widget.store!;
    }
    final scoped = FavoritesStoreScope.maybeOf(context);
    if (scoped != null) {
      return scoped;
    }
    return _localStore ??= FavoritesStore();
  }

  void _openDetails(FavoriteProduct item) {
    final exploreProduct = SampleFavoritesData.findExploreProductById(
      item.productId,
    );
    if (exploreProduct != null) {
      Navigator.of(context).pushNamed(
        AppRoutes.productDetails,
        arguments: exploreProduct,
      );
      return;
    }
    Navigator.of(context).pushNamed(
      AppRoutes.compare,
      arguments: item.productId,
    );
  }

  void _openCompare(FavoriteProduct item) {
    Navigator.of(context).pushNamed(
      AppRoutes.compare,
      arguments: item.productId,
    );
  }

  void _removeItem(FavoritesStore store, FavoriteProduct item) {
    store.removeFavorite(item.productId);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Removed ${item.name} from Favorites'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => store.restoreFavorite(item),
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
        final categories = store.categories;
        final activeCategory =
            _selectedCategory != null && categories.contains(_selectedCategory)
                ? _selectedCategory
                : null;
        final visibleItems = store.filtered(
          categoryLabel: activeCategory,
          searchQuery: _searchQuery,
          sortOption: _sortOption,
        );
        final hasFilters =
            activeCategory != null || _searchQuery.trim().isNotEmpty;

        return Scaffold(
          key: _scaffoldKey,
          backgroundColor: AppColors.bgPrimary,
          drawer: const TipidoNavigationDrawer(currentRoute: AppRoutes.favorites),
          body: SafeArea(
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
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
                        'Favorites',
                        style: AppTextStyles.heading3,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    TipidoIconButton(
                      tooltip: 'Open notifications',
                      icon: const Icon(
                        Icons.notifications_none_rounded,
                        size: 20,
                        color: AppColors.textPrimary,
                      ),
                      onPressed: () {
                        Navigator.of(context).pushNamed(AppRoutes.notifications);
                      },
                    ),
                  ],
                ),
                AppSpacing.vMd,
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${store.count} Saved ${store.count == 1 ? 'Product' : 'Products'}',
                        style: AppTextStyles.heading3,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    AppSpacing.hXs,
                    GestureDetector(
                      onTap: () {
                        Navigator.of(context).pushNamed(AppRoutes.notifications);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xs,
                          vertical: 4,
                        ),
                        decoration: const BoxDecoration(
                          color: AppColors.accentSoft,
                          borderRadius: AppRadius.full,
                        ),
                        child: Text(
                          'Alerts & Updates',
                          style: AppTextStyles.captionMicro.copyWith(
                            color: AppColors.textAccent,
                            fontWeight: AppFontWeights.semiBold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                if (store.count > 0) ...[
                  AppSpacing.vSm,
                  TipidoTextField(
                    controller: _searchController,
                    hintText: 'Search saved products...',
                    textInputAction: TextInputAction.search,
                    onChanged: (value) {
                      setState(() => _searchQuery = value);
                    },
                    prefixIcon: const TipidoIcon(
                      AppAssets.iconSearch,
                      size: TipidoIconSizes.sm,
                      color: AppColors.textSecondary,
                    ),
                    suffixIcon: _searchQuery.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Clear search',
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                            icon: const TipidoIcon(
                              AppAssets.iconClose,
                              size: TipidoIconSizes.sm,
                              color: AppColors.textSecondary,
                            ),
                          ),
                  ),
                  AppSpacing.vSm,
                  SizedBox(
                    height: 36,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      clipBehavior: Clip.none,
                      children: [
                        _FilterChipPill(
                          label: 'All',
                          selected: activeCategory == null,
                          onTap: () => setState(() => _selectedCategory = null),
                        ),
                        for (final category in categories) ...[
                          AppSpacing.hXs,
                          _FilterChipPill(
                            label: category,
                            selected: activeCategory == category,
                            onTap: () =>
                                setState(() => _selectedCategory = category),
                          ),
                        ],
                      ],
                    ),
                  ),
                  AppSpacing.vXs,
                  Row(
                    children: [
                      const Text('SORT BY', style: AppTextStyles.eyebrow),
                      AppSpacing.hSm,
                      Expanded(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: FavoriteSortOption.values.map((option) {
                              final selected = option == _sortOption;
                              return Padding(
                                padding: const EdgeInsets.only(right: 6),
                                child: GestureDetector(
                                  onTap: () =>
                                      setState(() => _sortOption = option),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: selected
                                          ? AppColors.accentSoft
                                          : AppColors.bgSurfaceInset,
                                      borderRadius: AppRadius.full,
                                      border: Border.all(
                                        color: selected
                                            ? AppColors.accentPrimary
                                            : AppColors.borderSubtle,
                                      ),
                                    ),
                                    child: Text(
                                      option.label,
                                      style: AppTextStyles.captionMicro.copyWith(
                                        color: selected
                                            ? AppColors.textAccent
                                            : AppColors.textSecondary,
                                        fontWeight: selected
                                            ? AppFontWeights.semiBold
                                            : AppFontWeights.medium,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                AppSpacing.vMd,
                if (store.count == 0)
                  DashboardEmptyState(
                    title: 'No saved products yet',
                    message:
                        'Bookmark products in Explore, Product Details, or Compare to keep your essentials handy.',
                    actionLabel: 'Browse Explore',
                    onActionPressed: () {
                      Navigator.of(context).pushNamed(AppRoutes.explore);
                    },
                    icon: Icons.bookmark_border_rounded,
                  )
                else if (visibleItems.isEmpty)
                  DashboardEmptyState(
                    title: 'No matching saved products',
                    message:
                        'Try a different search keyword or reset your category filter.',
                    actionLabel: hasFilters ? 'Reset filters' : null,
                    onActionPressed: hasFilters
                        ? () {
                            _searchController.clear();
                            setState(() {
                              _selectedCategory = null;
                              _searchQuery = '';
                            });
                          }
                        : null,
                    icon: Icons.search_off_rounded,
                  )
                else ...[
                  for (final item in visibleItems) ...[
                    FavoriteProductCard(
                      item: item,
                      onOpenDetails: () => _openDetails(item),
                      onCompare: () => _openCompare(item),
                      onRemove: () => _removeItem(store, item),
                    ),
                    AppSpacing.vSm,
                  ],
                  AppSpacing.vSm,
                  const Text(
                    'Displayed prices reflect the lowest valid sample catalog price — not live store prices.',
                    style: AppTextStyles.captionMicro,
                    textAlign: TextAlign.center,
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

class _FilterChipPill extends StatelessWidget {
  const _FilterChipPill({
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
