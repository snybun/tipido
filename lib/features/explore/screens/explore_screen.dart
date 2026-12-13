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
import '../../../core/widgets/tipido_secondary_button.dart';
import '../../../core/widgets/tipido_text_field.dart';
import '../../favorites/state/favorites_store.dart';
import '../../home/widgets/dashboard_states.dart';
import '../../shopping_list/state/shopping_list_store.dart';
import '../data/sample_products_data.dart';
import '../models/product.dart';
import '../services/recent_searches_store.dart';
import '../utils/product_filter.dart';
import '../widgets/affordable_alternatives_section.dart';
import '../widgets/explore_category_card.dart';
import '../widgets/explore_filter_bar.dart';
import '../widgets/product_card.dart';
import '../widgets/product_sort_sheet.dart';
import '../widgets/recent_searches_section.dart';
import '../widgets/search_suggestions_panel.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({
    super.key,
    this.recentSearchesStore,
  });

  final RecentSearchesStore? recentSearchesStore;

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();
  String _searchQuery = '';
  String? _selectedCategoryId;
  bool _onlyBestSavings = false;
  ProductSortOption _sortOption = ProductSortOption.featured;
  bool _showSuggestions = false;

  RecentSearchesStore get _recentStore =>
      widget.recentSearchesStore ?? RecentSearchesStore.instance;

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _toggleCategory(String categoryId) {
    setState(() {
      _selectedCategoryId =
          _selectedCategoryId == categoryId ? null : categoryId;
    });
  }

  void _handleSearchChanged(String value) {
    setState(() {
      _searchQuery = value.trim();
      _showSuggestions = _searchQuery.isNotEmpty;
    });
  }

  void _submitSearch(String value) {
    final trimmed = value.trim();
    if (trimmed.isNotEmpty) {
      _recentStore.add(trimmed);
    }
    setState(() {
      _searchQuery = trimmed;
      _showSuggestions = false;
    });
  }

  void _applySuggestion(String value) {
    final trimmed = value.trim();
    _searchController.text = trimmed;
    _searchController.selection =
        TextSelection.collapsed(offset: trimmed.length);
    if (trimmed.isNotEmpty) {
      _recentStore.add(trimmed);
    }
    setState(() {
      _searchQuery = trimmed;
      _showSuggestions = false;
    });
    _searchFocusNode.unfocus();
  }

  void _removeRecentSearch(String query) {
    setState(() {
      _recentStore.remove(query);
    });
  }

  void _clearRecentSearches() {
    setState(() {
      _recentStore.clear();
    });
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
      _showSuggestions = false;
    });
  }

  void _resetFilters() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
      _selectedCategoryId = null;
      _onlyBestSavings = false;
      _sortOption = ProductSortOption.featured;
      _showSuggestions = false;
    });
  }

  void _openSortSheet() {
    ProductSortSheet.show(
      context,
      selectedOption: _sortOption,
      onSelected: (option) {
        setState(() => _sortOption = option);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final shoppingListStore = ShoppingListStoreScope.maybeOf(context);
    final favoritesStore = FavoritesStoreScope.maybeOf(context);
    final visibleProducts = ProductFilter.apply(
      products: SampleProductsData.products,
      query: _searchQuery,
      categoryId: _selectedCategoryId,
      onlyBestSavings: _onlyBestSavings,
      sortOption: _sortOption,
    );
    final suggestions = _showSuggestions
        ? ProductFilter.buildSuggestions(
            query: _searchQuery,
            products: SampleProductsData.products,
            categories: SampleProductsData.categories,
          )
        : const <String>[];
    final selectedCategory = _selectedCategoryId == null
        ? null
        : SampleProductsData.categoryById(_selectedCategoryId!);
    final swapReference = visibleProducts.isNotEmpty
        ? visibleProducts.firstWhere(
            (product) => ProductFilter.findBudgetAlternatives(
              product: product,
              allProducts: SampleProductsData.products,
            ).isNotEmpty,
            orElse: () => visibleProducts.first,
          )
        : null;
    final featuredAlternatives = swapReference == null
        ? const <Product>[]
        : ProductFilter.findBudgetAlternatives(
            product: swapReference,
            allProducts: SampleProductsData.products,
          );

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.bgPrimary,
      drawer: const TipidoNavigationDrawer(currentRoute: AppRoutes.explore),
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
                const Expanded(
                  child: Text(
                    'Explore',
                    style: AppTextStyles.heading3,
                    textAlign: TextAlign.center,
                  ),
                ),
                TipidoIconButton(
                  tooltip: 'Search products',
                  icon: const TipidoIcon(
                    AppAssets.iconSearch,
                    size: 20,
                  ),
                  onPressed: () => _searchFocusNode.requestFocus(),
                ),
              ],
            ),
            AppSpacing.vMd,
            TipidoTextField(
              controller: _searchController,
              focusNode: _searchFocusNode,
              hintText: 'Search categories or products...',
              textInputAction: TextInputAction.search,
              onChanged: _handleSearchChanged,
              onSubmitted: _submitSearch,
              prefixIcon: const TipidoIcon(
                AppAssets.iconSearch,
                size: TipidoIconSizes.sm,
                color: AppColors.textSecondary,
              ),
              suffixIcon: _searchQuery.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear search',
                      onPressed: _clearSearch,
                      icon: const TipidoIcon(
                        AppAssets.iconClose,
                        size: TipidoIconSizes.sm,
                        color: AppColors.textSecondary,
                      ),
                    ),
            ),
            if (suggestions.isNotEmpty) ...[
              AppSpacing.vXs,
              SearchSuggestionsPanel(
                suggestions: suggestions,
                onSelect: _applySuggestion,
              ),
            ] else if (_searchQuery.isEmpty &&
                _recentStore.searches.isNotEmpty) ...[
              AppSpacing.vMd,
              RecentSearchesSection(
                searches: _recentStore.searches,
                onSelect: _applySuggestion,
                onRemove: _removeRecentSearch,
                onClearAll: _clearRecentSearches,
              ),
            ],
            AppSpacing.vLg,
            SectionHeader(
              title: 'Categories',
              actionLabel: selectedCategory != null ? 'View all' : null,
              onActionPressed: selectedCategory != null
                  ? () => setState(() => _selectedCategoryId = null)
                  : null,
            ),
            AppSpacing.vSm,
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: SampleProductsData.categories.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: AppSpacing.sm,
                crossAxisSpacing: AppSpacing.sm,
                mainAxisExtent: 140,
              ),
              itemBuilder: (_, index) {
                final category = SampleProductsData.categories[index];
                return ExploreCategoryCard(
                  category: category,
                  itemCount: SampleProductsData.productCountForCategory(
                    category.id,
                  ),
                  isSelected: _selectedCategoryId == category.id,
                  onTap: () => _toggleCategory(category.id),
                );
              },
            ),
            AppSpacing.vLg,
            ExploreFilterBar(
              categories: SampleProductsData.categories,
              selectedCategoryId: _selectedCategoryId,
              onlyBestSavings: _onlyBestSavings,
              onCategorySelected: (categoryId) {
                setState(() => _selectedCategoryId = categoryId);
              },
              onToggleBestSavings: () {
                setState(() => _onlyBestSavings = !_onlyBestSavings);
              },
            ),
            AppSpacing.vMd,
            SectionHeader(
              title: selectedCategory == null
                  ? 'All Sample Products (${visibleProducts.length})'
                  : 'Browse · ${selectedCategory.name} (${visibleProducts.length})',
              actionLabel: 'Sort: ${_sortOption.label}',
              onActionPressed: _openSortSheet,
            ),
            AppSpacing.vSm,
            if (visibleProducts.isEmpty)
              DashboardEmptyState(
                title: 'No matching sample products',
                message:
                    'Try searching another product name, brand, or clear your active filter.',
                actionLabel: 'Clear search',
                onActionPressed: _resetFilters,
              )
            else
              for (final product in visibleProducts) ...[
                ProductCard(
                  product: product,
                  categoryLabel:
                      SampleProductsData.categoryById(product.categoryId)?.name,
                  inListQuantity:
                      shoppingListStore?.quantityForProduct(product.id) ?? 0,
                  isFavorite: favoritesStore?.isFavorite(product.id) ?? false,
                  onToggleFavorite: favoritesStore == null
                      ? null
                      : () {
                          final saved = favoritesStore.toggleProduct(product);
                          ScaffoldMessenger.of(context)
                            ..hideCurrentSnackBar()
                            ..showSnackBar(
                              SnackBar(
                                content: Text(
                                  saved
                                      ? 'Saved ${product.name} to Favorites'
                                      : 'Removed ${product.name} from Favorites',
                                ),
                              ),
                            );
                        },
                  onAddToList: shoppingListStore == null
                      ? null
                      : () {
                          shoppingListStore.addProduct(product);
                          ScaffoldMessenger.of(context)
                            ..hideCurrentSnackBar()
                            ..showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Added ${product.name} to shopping list',
                                ),
                                action: SnackBarAction(
                                  label: 'View',
                                  onPressed: () {
                                    Navigator.of(context).pushNamed(
                                      AppRoutes.shoppingList,
                                    );
                                  },
                                ),
                              ),
                            );
                        },
                  onTap: () {
                    Navigator.of(context).pushNamed(
                      AppRoutes.productDetails,
                      arguments: product,
                    );
                  },
                ),
                AppSpacing.vSm,
              ],
            if (swapReference != null && featuredAlternatives.isNotEmpty) ...[
              AppSpacing.vMd,
              AffordableAlternativesSection(
                currentProduct: swapReference,
                alternatives: featuredAlternatives,
                onSelectAlternative: (alternative) {
                  Navigator.of(context).pushNamed(
                    AppRoutes.productDetails,
                    arguments: alternative,
                  );
                },
              ),
            ],
            AppSpacing.vMd,
            const Text(
              'Sample catalog and prices shown for preview — live store data is not connected yet.',
              style: AppTextStyles.captionMicro,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
