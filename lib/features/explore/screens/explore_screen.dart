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
import '../data/sample_products_data.dart';
import '../widgets/explore_category_card.dart';
import '../widgets/product_card.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  String? _selectedCategoryId;

  void _toggleCategory(String categoryId) {
    setState(() {
      _selectedCategoryId =
          _selectedCategoryId == categoryId ? null : categoryId;
    });
  }

  @override
  Widget build(BuildContext context) {
    final visibleProducts = _selectedCategoryId == null
        ? SampleProductsData.products
        : SampleProductsData.products
            .where((product) => product.categoryId == _selectedCategoryId)
            .toList();
    final selectedCategory = _selectedCategoryId == null
        ? null
        : SampleProductsData.categoryById(_selectedCategoryId!);

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.bgPrimary,
      drawer: const TipidoNavigationDrawer(currentRoute: AppRoutes.explore),
      body: SafeArea(
        child: ListView(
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
                  onPressed: () {},
                ),
              ],
            ),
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
                mainAxisExtent: 118,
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
            SectionHeader(
              title: selectedCategory == null
                  ? 'All Sample Products (${visibleProducts.length})'
                  : 'Browse · ${selectedCategory.name} (${visibleProducts.length})',
              actionLabel: 'Sample prices',
            ),
            AppSpacing.vSm,
            for (final product in visibleProducts) ...[
              ProductCard(
                product: product,
                categoryLabel:
                    SampleProductsData.categoryById(product.categoryId)?.name,
                onTap: () {
                  Navigator.of(context).pushNamed(
                    AppRoutes.productDetails,
                    arguments: product,
                  );
                },
              ),
              AppSpacing.vSm,
            ],
          ],
        ),
      ),
    );
  }
}
