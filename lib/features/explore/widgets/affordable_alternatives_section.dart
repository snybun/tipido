import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/tipido_card.dart';
import '../data/sample_products_data.dart';
import '../models/product.dart';

class AffordableAlternativesSection extends StatelessWidget {
  const AffordableAlternativesSection({
    super.key,
    required this.currentProduct,
    required this.alternatives,
    required this.onSelectAlternative,
  });

  final Product currentProduct;
  final List<Product> alternatives;
  final ValueChanged<Product> onSelectAlternative;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader(
          title: 'Budget-Friendly Alternatives',
          actionLabel: 'Sample swaps',
        ),
        AppSpacing.vSm,
        if (alternatives.isEmpty)
          const TipidoCard(
            style: TipidoCardStyle.inset,
            padding: AppSpacing.cardCompactPadding,
            child: Text(
              'This item is already the lowest-priced sample option available in its category.',
              style: AppTextStyles.bodySmall,
            ),
          )
        else
          for (final alternative in alternatives) ...[
            _AlternativeCard(
              currentProduct: currentProduct,
              alternative: alternative,
              onTap: () => onSelectAlternative(alternative),
            ),
            AppSpacing.vSm,
          ],
      ],
    );
  }
}

class _AlternativeCard extends StatelessWidget {
  const _AlternativeCard({
    required this.currentProduct,
    required this.alternative,
    required this.onTap,
  });

  final Product currentProduct;
  final Product alternative;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final savings = (currentProduct.lowestPrice - alternative.lowestPrice)
        .clamp(0.0, double.infinity);

    return TipidoCard(
      style: TipidoCardStyle.raised,
      padding: AppSpacing.cardCompactPadding,
      onTap: onTap,
      child: Row(
        children: [
          ClipRRect(
            borderRadius: AppRadius.button,
            child: SvgPicture.asset(
              alternative.imageAsset,
              width: 52,
              height: 52,
            ),
          ),
          AppSpacing.hSm,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  alternative.name,
                  style: AppTextStyles.bodyMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                AppSpacing.vXxs,
                Text(
                  '${alternative.brand} · ${alternative.lowestOffer.storeName}',
                  style: AppTextStyles.captionMicro,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                AppSpacing.vXxs,
                Text(
                  '${SampleProductsData.formatPeso(alternative.lowestPrice)} vs '
                  '${SampleProductsData.formatPeso(currentProduct.lowestPrice)}',
                  style: AppTextStyles.captionMicro.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          AppSpacing.hSm,
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                SampleProductsData.formatPeso(alternative.lowestPrice),
                style: AppTextStyles.labelButton,
              ),
              if (savings > 0) ...[
                AppSpacing.vXxs,
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xs,
                    vertical: 3,
                  ),
                  decoration: const BoxDecoration(
                    color: AppColors.accentSoft,
                    borderRadius: AppRadius.full,
                  ),
                  child: Text(
                    'Save ${SampleProductsData.formatPeso(savings)}',
                    style: AppTextStyles.captionMicro.copyWith(
                      color: AppColors.textAccent,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

