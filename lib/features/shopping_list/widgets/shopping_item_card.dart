import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/tipido_card.dart';
import '../data/sample_shopping_list_data.dart';
import '../models/shopping_list_models.dart';

class ShoppingItemCard extends StatelessWidget {
  const ShoppingItemCard({
    super.key,
    required this.item,
    required this.onRemove,
    this.onIncrement,
    this.onDecrement,
    this.onTogglePurchased,
  });

  final ShoppingListItem item;
  final VoidCallback onRemove;
  final VoidCallback? onIncrement;
  final VoidCallback? onDecrement;
  final VoidCallback? onTogglePurchased;

  @override
  Widget build(BuildContext context) {
    final unitEstimate = item.hasValidPrice
        ? 'Est. ${SampleShoppingListData.formatPeso(item.estimatedUnitPrice!)} each'
            '${item.storeName != null ? ' · ${item.storeName}' : ''}'
        : 'Price estimate unavailable';

    final lineEstimate = item.hasValidPrice
        ? 'Est. ${SampleShoppingListData.formatPeso(item.estimatedLineTotal!)}'
        : 'No price';

    return TipidoCard(
      style: item.isPurchased ? TipidoCardStyle.inset : TipidoCardStyle.raised,
      padding: AppSpacing.cardCompactPadding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (item.imageAsset != null)
            ClipRRect(
              borderRadius: AppRadius.small,
              child: SvgPicture.asset(
                item.imageAsset!,
                width: 48,
                height: 48,
              ),
            )
          else
            Container(
              width: 48,
              height: 48,
              decoration: const BoxDecoration(
                color: AppColors.accentSoft,
                borderRadius: AppRadius.small,
              ),
              child: const Icon(
                Icons.shopping_bag_outlined,
                size: 22,
                color: AppColors.textAccent,
              ),
            ),
          AppSpacing.hSm,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.name,
                            style: AppTextStyles.bodyMedium.copyWith(
                              fontWeight: AppFontWeights.semiBold,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (item.brand != null || item.unit != null)
                            Text(
                              [
                                if (item.brand != null) item.brand!,
                                if (item.unit != null) item.unit!,
                              ].join(' · '),
                              style: AppTextStyles.captionMicro,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Remove ${item.name}',
                      onPressed: onRemove,
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 28,
                        minHeight: 28,
                      ),
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        size: 18,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                AppSpacing.vXxs,
                Text(
                  unitEstimate,
                  style: AppTextStyles.captionMicro,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                AppSpacing.vXs,
                Row(
                  children: [
                    Text(
                      'Qty ${item.quantity}',
                      style: AppTextStyles.captionMicro.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: AppFontWeights.semiBold,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      lineEstimate,
                      style: item.hasValidPrice
                          ? AppTextStyles.labelButton.copyWith(
                              color: AppColors.textPrimary,
                            )
                          : AppTextStyles.captionMicro,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
