import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/tipido_card.dart';
import '../../../core/widgets/tipido_primary_button.dart';
import '../../../core/widgets/tipido_secondary_button.dart';
import '../../favorites/state/favorites_store.dart';
import '../../shopping_list/state/shopping_list_store.dart';
import '../data/sample_products_data.dart';
import '../models/product.dart';
import '../utils/product_filter.dart';
import '../widgets/affordable_alternatives_section.dart';

class ProductDetailsScreen extends StatelessWidget {
  const ProductDetailsScreen({
    super.key,
    required this.product,
  });

  final Product product;

  @override
  Widget build(BuildContext context) {
    final shoppingListStore = ShoppingListStoreScope.maybeOf(context);
    final favoritesStore = FavoritesStoreScope.maybeOf(context);
    final inListQty = shoppingListStore?.quantityForProduct(product.id) ?? 0;
    final isFavorite = favoritesStore?.isFavorite(product.id) ?? false;
    final category = SampleProductsData.categoryById(product.categoryId);
    final offers = product.sortedOffers;
    final lowestPrice = product.lowestPrice;
    final alternatives = ProductFilter.findBudgetAlternatives(
      product: product,
      allProducts: SampleProductsData.products,
    );

    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: SafeArea(
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.lg,
            AppSpacing.xl,
            AppSpacing.xxl,
          ),
          children: [
            Row(
              children: [
                TipidoIconButton(
                  tooltip: 'Back',
                  icon: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    size: 18,
                  ),
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
                const Expanded(
                  child: Text(
                    'Product Details',
                    style: AppTextStyles.heading3,
                    textAlign: TextAlign.center,
                  ),
                ),
                if (favoritesStore != null)
                  TipidoIconButton(
                    tooltip: isFavorite
                        ? 'Remove from favorites'
                        : 'Save to favorites',
                    icon: Icon(
                      isFavorite
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_border_rounded,
                      size: 20,
                      color: isFavorite
                          ? AppColors.accentPrimary
                          : AppColors.textPrimary,
                    ),
                    onPressed: () {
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
                  )
                else
                  const SizedBox(width: 44),
              ],
            ),
            AppSpacing.vLg,
            TipidoCard(
              style: TipidoCardStyle.raised,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: AppRadius.card,
                        child: SvgPicture.asset(
                          product.imageAsset,
                          width: 80,
                          height: 80,
                        ),
                      ),
                      AppSpacing.hMd,
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (category != null)
                              Text(
                                category.name.toUpperCase(),
                                style: AppTextStyles.accentEyebrow,
                              ),
                            AppSpacing.vXxs,
                            Text(
                              product.name,
                              style: AppTextStyles.heading2,
                            ),
                            AppSpacing.vXxs,
                            Text(
                              '${product.brand} · ${product.unit}',
                              style: AppTextStyles.bodySmall,
                            ),
                            AppSpacing.vXs,
                            Text(
                              'Range ${SampleProductsData.formatPeso(product.lowestPrice)} – '
                              '${SampleProductsData.formatPeso(product.highestPrice)} (Sample)',
                              style: AppTextStyles.captionMicro,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  AppSpacing.vMd,
                  const Divider(),
                  AppSpacing.vMd,
                  const Text('DESCRIPTION', style: AppTextStyles.eyebrow),
                  AppSpacing.vXs,
                  Text(
                    product.description,
                    style: AppTextStyles.bodyRegular,
                  ),
                ],
              ),
            ),
            AppSpacing.vLg,
            SectionHeader(
              title: 'Available Sample Prices (${offers.length})',
              actionLabel: 'Lowest first',
            ),
            AppSpacing.vSm,
            for (var i = 0; i < offers.length; i++) ...[
              _StoreOfferTile(
                offer: offers[i],
                isLowest: i == 0,
                differenceFromLowest: offers[i].samplePrice - lowestPrice,
              ),
              AppSpacing.vSm,
            ],
            AppSpacing.vMd,
            AffordableAlternativesSection(
              currentProduct: product,
              alternatives: alternatives,
              onSelectAlternative: (alternative) {
                Navigator.of(context).pushReplacementNamed(
                  AppRoutes.productDetails,
                  arguments: alternative,
                );
              },
            ),
            AppSpacing.vMd,
            if (shoppingListStore != null) ...[
              TipidoSecondaryButton(
                label: inListQty > 0
                    ? 'Add +1 (In List: $inListQty)'
                    : 'Add to Shopping List',
                onPressed: () {
                  shoppingListStore.addProduct(product);
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      SnackBar(
                        content: Text('Added ${product.name} to shopping list'),
                        action: SnackBarAction(
                          label: 'View List',
                          onPressed: () {
                            Navigator.of(context).pushNamed(
                              AppRoutes.shoppingList,
                            );
                          },
                        ),
                      ),
                    );
                },
              ),
              AppSpacing.vSm,
            ],
            TipidoPrimaryButton(
              label: 'Compare Prices',
              onPressed: () {
                Navigator.of(context).pushNamed(
                  AppRoutes.compare,
                  arguments: product.id,
                );
              },
            ),
            AppSpacing.vMd,
            const Text(
              'Store listings and prices are sample data for preview — not live store prices.',
              style: AppTextStyles.captionMicro,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _StoreOfferTile extends StatelessWidget {
  const _StoreOfferTile({
    required this.offer,
    required this.isLowest,
    required this.differenceFromLowest,
  });

  final StorePriceOffer offer;
  final bool isLowest;
  final double differenceFromLowest;

  @override
  Widget build(BuildContext context) {
    return TipidoCard(
      style: isLowest ? TipidoCardStyle.accentTint : TipidoCardStyle.raised,
      padding: AppSpacing.cardCompactPadding,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isLowest) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xs,
                      vertical: 3,
                    ),
                    decoration: const BoxDecoration(
                      color: AppColors.accentPrimary,
                      borderRadius: AppRadius.full,
                    ),
                    child: Text(
                      'LOWEST SAMPLE',
                      style: AppTextStyles.captionMicro.copyWith(
                        color: AppColors.textOnAccent,
                      ),
                    ),
                  ),
                  AppSpacing.vXs,
                ],
                Text(offer.storeName, style: AppTextStyles.bodyMedium),
                AppSpacing.vXxs,
                Text(
                  '${offer.branchLabel} · ${offer.distanceKm.toStringAsFixed(1)} km away',
                  style: AppTextStyles.captionMicro,
                ),
              ],
            ),
          ),
          AppSpacing.hSm,
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                SampleProductsData.formatPeso(offer.samplePrice),
                style: AppTextStyles.heading3,
              ),
              if (!isLowest && differenceFromLowest > 0) ...[
                AppSpacing.vXxs,
                Text(
                  '+${SampleProductsData.formatPeso(differenceFromLowest)} more',
                  style: AppTextStyles.captionMicro,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
