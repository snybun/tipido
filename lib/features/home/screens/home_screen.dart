import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/hamburger_menu_button.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/tipido_card.dart';
import '../../../core/widgets/tipido_icon.dart';
import '../../../core/widgets/tipido_navigation_drawer.dart';
import '../../auth/models/auth_user.dart';
import '../../auth/services/auth_service.dart';
import '../../profile/state/profile_store.dart';
import '../data/sample_dashboard_data.dart';
import '../models/dashboard_models.dart';
import '../widgets/budget_overview_card.dart';
import '../widgets/category_chip_card.dart';
import '../widgets/dashboard_header.dart';
import '../widgets/dashboard_search_bar.dart';
import '../widgets/dashboard_states.dart';
import '../widgets/product_deal_card.dart';
import '../widgets/recent_product_row.dart';
import '../widgets/spending_summary_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    this.initialLoading = false,
  });

  final bool initialLoading;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  final _searchController = TextEditingController();
  String _searchQuery = '';
  String? _selectedCategoryId;
  late bool _isLoading;

  @override
  void initState() {
    super.initState();
    _isLoading = widget.initialLoading;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _handleSearchChanged(String value) {
    setState(() {
      _searchQuery = value.trim();
    });
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
    });
  }

  void _clearAllFilters() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
      _selectedCategoryId = null;
    });
  }

  void _toggleCategory(String categoryId) {
    setState(() {
      _selectedCategoryId =
          _selectedCategoryId == categoryId ? null : categoryId;
    });
  }

  List<DashboardProduct> _filterProducts(List<DashboardProduct> items) {
    final query = _searchQuery.toLowerCase();
    return items.where((item) {
      final matchesCategory =
          _selectedCategoryId == null || item.categoryId == _selectedCategoryId;
      final matchesQuery = query.isEmpty ||
          item.name.toLowerCase().contains(query) ||
          item.storeName.toLowerCase().contains(query);
      return matchesCategory && matchesQuery;
    }).toList();
  }

  void _openCompare() {
    Navigator.of(context).pushNamed(AppRoutes.compare);
  }

  Future<void> _handleRefresh() async {
    setState(() => _isLoading = true);
    await Future<void>.delayed(const Duration(milliseconds: 350));
    if (!mounted) {
      return;
    }
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final authUser = AuthServiceScope.of(context).currentUser;
    final profileStore = ProfileStoreScope.maybeOf(context);
    final user = (authUser != null && profileStore != null)
        ? AuthUser(
            uid: authUser.uid,
            email: authUser.email,
            displayName: profileStore.resolveProfile(authUser).fullName,
          )
        : authUser;
    final featured = _filterProducts(SampleDashboardData.featuredProducts);
    final recentlyViewed = _filterProducts(SampleDashboardData.recentlyViewed);
    final recommended = _filterProducts(
      SampleDashboardData.recommendedProducts,
    );

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.bgPrimary,
      drawer: const TipidoNavigationDrawer(currentRoute: AppRoutes.home),
      floatingActionButton: GestureDetector(
        onTap: _openCompare,
        child: Container(
          height: 46,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          decoration: const BoxDecoration(
            color: AppColors.accentPrimary,
            borderRadius: AppRadius.full,
            boxShadow: AppShadows.buttonAccent,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const TipidoIcon(
                AppAssets.iconCategories,
                size: TipidoIconSizes.sm,
                color: AppColors.textOnAccent,
              ),
              AppSpacing.hXs,
              Text(
                'Compare',
                style: AppTextStyles.labelButton.copyWith(
                  color: AppColors.textOnAccent,
                ),
              ),
            ],
          ),
        ),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.accentPrimary,
          backgroundColor: AppColors.bgSurfaceElevated,
          onRefresh: _handleRefresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.lg,
              AppSpacing.xl,
              96,
            ),
            children: [
            DashboardHeader(
              user: user,
              leading: HamburgerMenuButton(
                onPressed: () => _scaffoldKey.currentState?.openDrawer(),
              ),
              onNotificationsPressed: () {
                Navigator.of(context).pushNamed(AppRoutes.notifications);
              },
            ),
            AppSpacing.vMd,
            DashboardSearchBar(
              controller: _searchController,
              onChanged: _handleSearchChanged,
              onClear: _clearSearch,
            ),
            if (_searchQuery.isNotEmpty) ...[
              AppSpacing.vXs,
              Text(
                'Filtering sample items for "$_searchQuery"',
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ],
            AppSpacing.vMd,
            if (_isLoading)
              const DashboardLoadingView()
            else ...[
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: BudgetOverviewCard(
                        summary: SampleDashboardData.budgetSummary,
                        onTap: () =>
                            Navigator.of(context).pushNamed(AppRoutes.budget),
                      ),
                    ),
                    AppSpacing.hSm,
                    Expanded(
                      child: SpendingSummaryCard(
                        summary: SampleDashboardData.budgetSummary,
                        onTap: () =>
                            Navigator.of(context).pushNamed(AppRoutes.expenses),
                      ),
                    ),
                  ],
                ),
              ),
              AppSpacing.vLg,
              SectionHeader(
                title: 'Popular Categories',
                actionLabel: 'See all',
                onActionPressed: () =>
                    Navigator.of(context).pushNamed(AppRoutes.explore),
              ),
              AppSpacing.vSm,
              Row(
                children: [
                  for (var i = 0; i < SampleDashboardData.categories.length; i++) ...[
                    if (i > 0) AppSpacing.hXs,
                    Expanded(
                      child: CategoryChipCard(
                        category: SampleDashboardData.categories[i],
                        isSelected:
                            _selectedCategoryId == SampleDashboardData.categories[i].id,
                        onTap: () => _toggleCategory(
                          SampleDashboardData.categories[i].id,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              if (featured.isEmpty &&
                  recentlyViewed.isEmpty &&
                  recommended.isEmpty) ...[
                AppSpacing.vLg,
                DashboardEmptyState(
                  title: 'No matching sample items',
                  message:
                      'Try another product keyword or clear your active category filter.',
                  actionLabel: 'Reset filters',
                  onActionPressed: _clearAllFilters,
                ),
              ] else ...[
                AppSpacing.vLg,
                SectionHeader(
                  title: 'Featured Affordable',
                  actionLabel: 'Compare',
                  onActionPressed: _openCompare,
                ),
                AppSpacing.vSm,
                if (featured.isEmpty)
                  DashboardEmptyState(
                    title: 'No featured items in this view',
                    message:
                        'Clear the filter to view all sample affordable essentials.',
                    actionLabel: 'Show all',
                    onActionPressed: _clearAllFilters,
                    icon: Icons.local_offer_outlined,
                  )
                else
                  SizedBox(
                    height: 112,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      clipBehavior: Clip.none,
                      itemCount: featured.length,
                      separatorBuilder: (_, _) => AppSpacing.hSm,
                      itemBuilder: (_, index) {
                        return ProductDealCard(
                          product: featured[index],
                          width: 176,
                          onTap: _openCompare,
                        );
                      },
                    ),
                  ),
                AppSpacing.vLg,
                SectionHeader(
                  title: 'Recently Viewed',
                  actionLabel: 'Compare',
                  onActionPressed: _openCompare,
                ),
                AppSpacing.vSm,
                if (recentlyViewed.isEmpty)
                  const DashboardEmptyState(
                    title: 'No recent items match this filter',
                    message:
                        'Items you compare will appear here for quick access.',
                    icon: Icons.history_rounded,
                  )
                else
                  TipidoCard(
                    style: TipidoCardStyle.raised,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.sm,
                    ),
                    child: Column(
                      children: [
                        for (var i = 0; i < recentlyViewed.length; i++) ...[
                          if (i > 0)
                            const Padding(
                              padding: EdgeInsets.symmetric(
                                vertical: AppSpacing.sm,
                              ),
                              child: Divider(),
                            ),
                          RecentProductRow(
                            product: recentlyViewed[i],
                            onTap: _openCompare,
                          ),
                        ],
                      ],
                    ),
                  ),
                AppSpacing.vLg,
                SectionHeader(
                  title: 'Recommended Products',
                  actionLabel: 'Explore',
                  onActionPressed: () =>
                      Navigator.of(context).pushNamed(AppRoutes.explore),
                ),
                AppSpacing.vSm,
                if (recommended.isEmpty)
                  DashboardEmptyState(
                    title: 'No recommendations for this filter',
                    message:
                        'Reset your search or category filter to view sample picks.',
                    actionLabel: 'Show all',
                    onActionPressed: _clearAllFilters,
                    icon: Icons.auto_awesome_outlined,
                  )
                else
                  Row(
                    children: [
                      for (var i = 0; i < recommended.length; i++) ...[
                        if (i > 0) AppSpacing.hSm,
                        Expanded(
                          child: ProductDealCard(
                            product: recommended[i],
                            onTap: _openCompare,
                          ),
                        ),
                      ],
                        if (recommended.length == 1) ...[
                          AppSpacing.hSm,
                          const Expanded(child: SizedBox.shrink()),
                        ],
                      ],
                    ),
                ],
                AppSpacing.vLg,
                const Text(
                  'Sample products and prices are shown for layout preview — not live store data.',
                  style: AppTextStyles.captionMicro,
                  textAlign: TextAlign.center,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
