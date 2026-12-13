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
import '../data/sample_comparison_data.dart';
import '../models/comparison_models.dart';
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
  late ComparableProduct _selectedProduct;
  bool _isSaved = false;

  @override
  void initState() {
    super.initState();
    _selectedProduct = SampleComparisonData.findByIdOrDefault(
      widget.initialProductId,
    );
  }

  void _selectProduct(ComparableProduct product) {
    setState(() {
      _selectedProduct = product;
    });
  }

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.of(context).canPop();
    final listings = _selectedProduct.listings;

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
                  tooltip: _isSaved ? 'Remove from saved' : 'Save product',
                  icon: TipidoIcon(
                    AppAssets.iconSaved,
                    size: 20,
                    color: _isSaved
                        ? AppColors.accentPrimary
                        : AppColors.textPrimary,
                  ),
                  onPressed: () {
                    setState(() => _isSaved = !_isSaved);
                  },
                ),
              ],
            ),
            AppSpacing.vMd,
            SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                clipBehavior: Clip.none,
                itemCount: SampleComparisonData.products.length,
                separatorBuilder: (_, _) => AppSpacing.hXs,
                itemBuilder: (_, index) {
                  final product = SampleComparisonData.products[index];
                  final isSelected = product.id == _selectedProduct.id;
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
            AppSpacing.vLg,
            SectionHeader(
              title: 'Store Prices (${listings.length})',
              actionLabel: 'Sample listings',
            ),
            AppSpacing.vSm,
            for (final listing in listings) ...[
              StoreListingCard(listing: listing),
              AppSpacing.vSm,
            ],
          ],
        ),
      ),
    );
  }
}
