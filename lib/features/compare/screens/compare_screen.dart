import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/hamburger_menu_button.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/tipido_icon.dart';
import '../../../core/widgets/tipido_navigation_drawer.dart';
import '../../../core/widgets/tipido_secondary_button.dart';
import '../../../core/widgets/tipido_text_field.dart';
import '../../favorites/state/favorites_store.dart';
import '../../home/widgets/dashboard_states.dart';
import '../data/sample_comparison_data.dart';
import '../models/comparison_models.dart';
import '../utils/price_comparison_calculator.dart';
import '../utils/product_equivalence_validator.dart';
import '../widgets/comparison_filter_bar.dart';
import '../widgets/comparison_product_card.dart';
import '../widgets/comparison_summary_card.dart';
import '../widgets/store_listing_card.dart';

class CompareScreen extends StatefulWidget {
  const CompareScreen({
    super.key,
    this.initialProductId,
  });

  final String? initialProductId;

  @override
  State<CompareScreen> createState() => _CompareScreenState();
}

class _CompareScreenState extends State<CompareScreen> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  final _searchController = TextEditingController();
  late ComparableProduct _selectedProduct;
  String _searchQuery = '';
  ComparisonSortOption _sortOption = ComparisonSortOption.lowestToHighest;
  bool _inStockOnly = false;
  FavoritesStore? _localFavoritesStore;

  @override
  void initState() {
    super.initState();
    _selectedProduct = SampleComparisonData.findByIdOrDefault(
      widget.initialProductId,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _localFavoritesStore?.dispose();
    super.dispose();
  }

  FavoritesStore _resolveFavoritesStore(BuildContext context) {
    final scoped = FavoritesStoreScope.maybeOf(context);
    if (scoped != null) {
      return scoped;
    }
    return _localFavoritesStore ??= FavoritesStore(initialFavorites: const []);
  }

  void _toggleSaved(FavoritesStore favoritesStore, ComparableProduct product) {
    favoritesStore.toggleComparableProduct(product);
    if (_localFavoritesStore != null) {
      setState(() {});
    }
  }

  void _selectProduct(ComparableProduct product) {
    setState(() {
      _selectedProduct = product;
    });
  }

  List<ComparableProduct> get _matchingProducts {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) {
      return SampleComparisonData.products;
    }
    return SampleComparisonData.products.where((product) {
      return product.name.toLowerCase().contains(query) ||
          product.brand.toLowerCase().contains(query) ||
          product.categoryLabel.toLowerCase().contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.of(context).canPop();
    final favoritesStore = _resolveFavoritesStore(context);
    final matchingProducts = _matchingProducts;
    final activeProduct = matchingProducts.any((p) => p.id == _selectedProduct.id)
        ? _selectedProduct
        : (matchingProducts.isNotEmpty ? matchingProducts.first : null);
    final equivalence = activeProduct == null
        ? const EquivalenceResult(matching: [], excluded: [])
        : ProductEquivalenceValidator.partitionListings(activeProduct);
    final filteredListings = _inStockOnly
        ? equivalence.matching
            .where((l) => l.availability != StoreAvailability.outOfStock)
            .toList()
        : equivalence.matching;
    final listings = PriceComparisonCalculator.sortListings(
      filteredListings,
      sortOption: _sortOption,
    );
    final summary = PriceComparisonCalculator.summarize(listings);
    final lowestPrice = summary.lowestPrice;
    final highestPrice = summary.highestPrice;
    final potentialSavings = summary.potentialSavings;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.bgPrimary,
      drawer: const TipidoNavigationDrawer(currentRoute: AppRoutes.compare),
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
                    'Compare Prices',
                    style: AppTextStyles.heading3,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                TipidoIconButton(
                  tooltip: activeProduct != null &&
                          favoritesStore.isFavorite(activeProduct.id)
                      ? 'Remove from saved'
                      : 'Save product',
                  icon: TipidoIcon(
                    AppAssets.iconSaved,
                    size: 20,
                    color: activeProduct != null &&
                            favoritesStore.isFavorite(activeProduct.id)
                        ? AppColors.accentPrimary
                        : AppColors.textPrimary,
                  ),
                  onPressed: activeProduct == null
                      ? null
                      : () => _toggleSaved(favoritesStore, activeProduct),
                ),
              ],
            ),
            AppSpacing.vMd,
            TipidoTextField(
              controller: _searchController,
              hintText: 'Search products to compare...',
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
            if (matchingProducts.isNotEmpty) ...[
              AppSpacing.vSm,
              SizedBox(
                height: 36,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  clipBehavior: Clip.none,
                  itemCount: matchingProducts.length,
                  separatorBuilder: (_, _) => AppSpacing.hXs,
                  itemBuilder: (_, index) {
                    final product = matchingProducts[index];
                    final isSelected = product.id == activeProduct?.id;
                    return GestureDetector(
                      onTap: () => _selectProduct(product),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 120),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: AppSpacing.xs,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.accentPrimary
                              : AppColors.bgSurface,
                          borderRadius: AppRadius.full,
                          border: Border.all(
                            color: isSelected
                                ? AppColors.accentPrimary
                                : AppColors.borderSubtle,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          product.name,
                          style: AppTextStyles.captionMicro.copyWith(
                            color: isSelected
                                ? AppColors.textOnAccent
                                : AppColors.textPrimary,
                            fontWeight: isSelected
                                ? AppFontWeights.semiBold
                                : AppFontWeights.medium,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
            if (activeProduct == null) ...[
              AppSpacing.vLg,
              DashboardEmptyState(
                title: 'No matching products to compare',
                message:
                    'Try searching another sample product name or clear your search.',
                actionLabel: 'Clear search',
                onActionPressed: () {
                  _searchController.clear();
                  setState(() => _searchQuery = '');
                },
              ),
            ] else ...[
              AppSpacing.vSm,
              ComparisonFilterBar(
                sortOption: _sortOption,
                inStockOnly: _inStockOnly,
                onSortChanged: (option) {
                  setState(() => _sortOption = option);
                },
                onToggleInStockOnly: () {
                  setState(() => _inStockOnly = !_inStockOnly);
                },
              ),
              AppSpacing.vMd,
              ComparisonProductCard(
                product: activeProduct,
                isSaved: favoritesStore.isFavorite(activeProduct.id),
                onToggleSave: () => _toggleSaved(favoritesStore, activeProduct),
                lowestPrice: lowestPrice,
                highestPrice: highestPrice,
                potentialSavings: potentialSavings,
              ),
              if (summary.hasComparablePrices) ...[
                AppSpacing.vSm,
                ComparisonSummaryCard(summary: summary),
              ] else ...[
                AppSpacing.vSm,
                const DashboardEmptyState(
                  title: 'No comparable prices available',
                  message:
                      'Store price data is currently missing for this sample item, so lowest price and savings cannot be calculated.',
                  icon: Icons.price_change_outlined,
                ),
              ],
              AppSpacing.vLg,
              SectionHeader(
                title: 'Store Prices (${listings.length})',
                actionLabel: 'Sorted by ${_sortOption.label.toLowerCase()}',
              ),
              if (equivalence.excluded.isNotEmpty) ...[
                AppSpacing.vXs,
                Text(
                  '${equivalence.excluded.length} mismatched size/variant '
                  '${equivalence.excluded.length == 1 ? 'listing' : 'listings'} '
                  'excluded to keep comparison accurate.',
                  style: AppTextStyles.captionMicro.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
              AppSpacing.vSm,
              if (listings.isEmpty)
                DashboardEmptyState(
                  title: 'No matching store listings',
                  message: _inStockOnly
                      ? 'All matching stores are currently marked out of stock.'
                      : 'No store listings are available for this product yet.',
                  actionLabel: _inStockOnly ? 'Show all stores' : null,
                  onActionPressed: _inStockOnly
                      ? () => setState(() => _inStockOnly = false)
                      : null,
                  icon: Icons.storefront_outlined,
                )
              else
                for (final listing in listings) ...[
                  StoreListingCard(
                    listing: listing,
                    isCheapest: PriceComparisonCalculator.isCheapestListing(
                      listing,
                      lowestPrice,
                    ),
                    differenceFromLowest:
                        PriceComparisonCalculator.priceDifferenceFromLowest(
                      listing,
                      lowestPrice,
                    ),
                    savingsVsHighest:
                        PriceComparisonCalculator.savingsComparedToHighest(
                      listing,
                      highestPrice,
                    ),
                  ),
                  AppSpacing.vSm,
                ],
              AppSpacing.vMd,
              const Text(
                'Sample store prices are shown for comparison preview — prices are not real-time.',
                style: AppTextStyles.captionMicro,
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
