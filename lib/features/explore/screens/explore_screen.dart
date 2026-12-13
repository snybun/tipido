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
import '../widgets/product_card.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    const products = SampleProductsData.products;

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
              title: 'Products (${products.length})',
              actionLabel: 'Sample catalog',
            ),
            AppSpacing.vSm,
            for (final product in products) ...[
              ProductCard(
                product: product,
                categoryLabel:
                    SampleProductsData.categoryById(product.categoryId)?.name,
                onTap: () {},
              ),
              AppSpacing.vSm,
            ],
          ],
        ),
      ),
    );
  }
}
