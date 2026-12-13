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
          Tooltip(
            message: item.isPurchased
                ? 'Mark ${item.name} as unpurchased'
                : 'Mark ${item.name} as purchased',
            child: InkWell(
              onTap: onTogglePurchased,
              borderRadius: AppRadius.full,
              child: Padding(
                padding: const EdgeInsets.only(top: 10, right: 6),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 140),
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: item.isPurchased
                        ? AppColors.accentPrimary
                        : AppColors.bgSurface,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: item.isPurchased
                          ? AppColors.accentPrimary
                          : AppColors.borderSubtle,
                      width: 1.5,
                    ),
                  ),
                  child: item.isPurchased
                      ? const Icon(
                          Icons.check_rounded,
                          size: 15,
                          color: AppColors.textOnAccent,
                        )
                      : null,
                ),
              ),
            ),
          ),
          Opacity(
            opacity: item.isPurchased ? 0.55 : 1.0,
            child: item.imageAsset != null
                ? ClipRRect(
                    borderRadius: AppRadius.small,
                    child: SvgPicture.asset(
                      item.imageAsset!,
                      width: 44,
                      height: 44,
                    ),
                  )
                : Container(
                    width: 44,
                    height: 44,
                    decoration: const BoxDecoration(
                      color: AppColors.accentSoft,
                      borderRadius: AppRadius.small,
                    ),
                    child: const Icon(
                      Icons.shopping_bag_outlined,
                      size: 20,
                      color: AppColors.textAccent,
                    ),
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
                              color: item.isPurchased
                                  ? AppColors.textSecondary
                                  : AppColors.textPrimary,
                              decoration: item.isPurchased
                                  ? TextDecoration.lineThrough
                                  : TextDecoration.none,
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
                    _QuantityStepper(
                      itemName: item.name,
                      quantity: item.quantity,
                      onDecrement: item.quantity > 1 ? onDecrement : null,
                      onIncrement: onIncrement,
                    ),
                    AppSpacing.hSm,
                    Expanded(
                      child: Text(
                        lineEstimate,
                        textAlign: TextAlign.end,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: item.hasValidPrice
                            ? AppTextStyles.labelButton.copyWith(
                                color: item.isPurchased
                                    ? AppColors.textSecondary
                                    : AppColors.textPrimary,
                                decoration: item.isPurchased
                                    ? TextDecoration.lineThrough
                                    : TextDecoration.none,
                              )
                            : AppTextStyles.captionMicro,
                      ),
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

class _QuantityStepper extends StatelessWidget {
  const _QuantityStepper({
    required this.itemName,
    required this.quantity,
    this.onDecrement,
    this.onIncrement,
  });

  final String itemName;
  final int quantity;
  final VoidCallback? onDecrement;
  final VoidCallback? onIncrement;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgSurfaceInset,
        borderRadius: AppRadius.full,
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: 'Decrease quantity for $itemName',
            onPressed: onDecrement,
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
            icon: Icon(
              Icons.remove_rounded,
              size: 16,
              color: onDecrement == null
                  ? AppColors.borderSubtle
                  : AppColors.textPrimary,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Text(
              '$quantity',
              style: AppTextStyles.captionMicro.copyWith(
                color: AppColors.textPrimary,
                fontWeight: AppFontWeights.semiBold,
              ),
            ),
          ),
          IconButton(
            tooltip: 'Increase quantity for $itemName',
            onPressed: onIncrement,
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
            icon: const Icon(
              Icons.add_rounded,
              size: 16,
              color: AppColors.textAccent,
            ),
          ),
        ],
      ),
    );
  }
}
