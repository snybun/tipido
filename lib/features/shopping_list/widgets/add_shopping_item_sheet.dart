import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/tipido_primary_button.dart';
import '../../../core/widgets/tipido_text_field.dart';
import '../../compare/data/sample_comparison_data.dart';
import '../../compare/models/comparison_models.dart';
import '../../explore/data/sample_products_data.dart';
import '../../explore/models/product.dart';
import '../data/sample_shopping_list_data.dart';
import '../models/shopping_list_models.dart';
import '../state/shopping_list_store.dart';
import '../utils/shopping_price_resolver.dart';

Future<void> showAddShoppingItemSheet(
  BuildContext context, {
  required ShoppingListStore store,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.bgSurface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppRadius.xl),
      ),
    ),
    builder: (context) => _AddShoppingItemSheetContent(store: store),
  );
}

class _AddShoppingItemSheetContent extends StatefulWidget {
  const _AddShoppingItemSheetContent({required this.store});

  final ShoppingListStore store;

  @override
  State<_AddShoppingItemSheetContent> createState() =>
      _AddShoppingItemSheetContentState();
}

class _AddShoppingItemSheetContentState
    extends State<_AddShoppingItemSheetContent> {
  bool _showCustomTab = false;
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  int _customQuantity = 1;
  String? _errorMessage;

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  void _addCatalogProduct(Product product) {
    widget.store.addProduct(product);
    Navigator.of(context).pop();
  }

  void _addComparableProduct(ComparableProduct product) {
    widget.store.addComparableProduct(product);
    Navigator.of(context).pop();
  }

  void _submitCustom() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _errorMessage = 'Enter a product name.');
      return;
    }

    double? parsedPrice;
    final rawPrice = _priceController.text.trim().replaceAll(',', '');
    if (rawPrice.isNotEmpty) {
      parsedPrice = double.tryParse(rawPrice);
      if (parsedPrice == null || parsedPrice <= 0) {
        setState(
          () => _errorMessage = 'Enter a valid estimated price or leave empty.',
        );
        return;
      }
    }

    widget.store.addCustomItem(
      name: name,
      estimatedUnitPrice: parsedPrice,
      quantity: _customQuantity,
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final comparableIds = SampleComparisonData.products.map((p) => p.id).toSet();
    final extraExploreProducts = SampleProductsData.products
        .where((p) => !comparableIds.contains(p.id))
        .take(5)
        .toList();

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.lg,
        AppSpacing.xl,
        AppSpacing.xl + bottomInset,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.78,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: const BoxDecoration(
                    color: AppColors.borderSubtle,
                    borderRadius: AppRadius.full,
                  ),
                ),
              ),
              AppSpacing.vMd,
              const Text('Add to Shopping List', style: AppTextStyles.heading3),
              AppSpacing.vSm,
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppColors.bgSurfaceInset,
                  borderRadius: AppRadius.full,
                  border: Border.all(color: AppColors.borderSubtle),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _showCustomTab = false),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.xs,
                          ),
                          decoration: BoxDecoration(
                            color: !_showCustomTab
                                ? AppColors.accentPrimary
                                : Colors.transparent,
                            borderRadius: AppRadius.full,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'Sample Catalog',
                            style: AppTextStyles.captionMicro.copyWith(
                              color: !_showCustomTab
                                  ? AppColors.textOnAccent
                                  : AppColors.textSecondary,
                              fontWeight: AppFontWeights.semiBold,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _showCustomTab = true),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.xs,
                          ),
                          decoration: BoxDecoration(
                            color: _showCustomTab
                                ? AppColors.accentPrimary
                                : Colors.transparent,
                            borderRadius: AppRadius.full,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'Custom Item',
                            style: AppTextStyles.captionMicro.copyWith(
                              color: _showCustomTab
                                  ? AppColors.textOnAccent
                                  : AppColors.textSecondary,
                              fontWeight: AppFontWeights.semiBold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              AppSpacing.vMd,
              if (!_showCustomTab) ...[
                const Text(
                  'LOWEST VALID SAMPLE COMPARISON PRICE',
                  style: AppTextStyles.eyebrow,
                ),
                AppSpacing.vXs,
                for (final comparable in SampleComparisonData.products) ...[
                  _CatalogPickTile(
                    title: comparable.name,
                    subtitle: '${comparable.brand} · ${comparable.spec.displayLabel}',
                    estimate: ShoppingPriceResolver.fromComparable(comparable),
                    onTap: () => _addComparableProduct(comparable),
                  ),
                  AppSpacing.vXs,
                ],
                for (final product in extraExploreProducts) ...[
                  _CatalogPickTile(
                    title: product.name,
                    subtitle: '${product.brand} · ${product.unit}',
                    estimate: ShoppingPriceResolver.fromProduct(product),
                    onTap: () => _addCatalogProduct(product),
                  ),
                  AppSpacing.vXs,
                ],
              ] else ...[
                TipidoTextField(
                  controller: _nameController,
                  label: 'Item name',
                  hintText: 'e.g. Whole Wheat Bread',
                  textInputAction: TextInputAction.next,
                ),
                AppSpacing.vSm,
                TipidoTextField(
                  controller: _priceController,
                  label: 'Estimated unit price (₱, optional)',
                  hintText: 'Leave blank if price is unknown',
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _submitCustom(),
                ),
                AppSpacing.vSm,
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Quantity', style: AppTextStyles.bodyMedium),
                    Row(
                      children: [
                        IconButton(
                          tooltip: 'Decrease quantity',
                          onPressed: _customQuantity > 1
                              ? () => setState(() => _customQuantity--)
                              : null,
                          icon: const Icon(Icons.remove_circle_outline_rounded),
                        ),
                        Text(
                          '$_customQuantity',
                          style: AppTextStyles.heading3,
                        ),
                        IconButton(
                          tooltip: 'Increase quantity',
                          onPressed: () => setState(() => _customQuantity++),
                          icon: const Icon(Icons.add_circle_outline_rounded),
                        ),
                      ],
                    ),
                  ],
                ),
                if (_errorMessage != null) ...[
                  AppSpacing.vXs,
                  Text(
                    _errorMessage!,
                    style: AppTextStyles.captionMicro.copyWith(
                      color: AppColors.statusDanger,
                    ),
                  ),
                ],
                AppSpacing.vMd,
                TipidoPrimaryButton(
                  label: 'Add Item',
                  onPressed: _submitCustom,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _CatalogPickTile extends StatelessWidget {
  const _CatalogPickTile({
    required this.title,
    required this.subtitle,
    required this.estimate,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final ResolvedPriceEstimate estimate;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hasPrice = estimate.hasValidPrice;
    final unitPrice = estimate.unitPrice;
    final storeName = estimate.storeName;

    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.button,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: AppColors.bgSurfaceInset,
          borderRadius: AppRadius.button,
          border: Border.all(color: AppColors.borderSubtle),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.bodyMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    storeName != null
                        ? '$subtitle · Est. from $storeName'
                        : subtitle,
                    style: AppTextStyles.captionMicro,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            AppSpacing.hSm,
            Text(
              hasPrice
                  ? SampleShoppingListData.formatPeso(unitPrice!)
                  : 'No price',
              style: hasPrice
                  ? AppTextStyles.labelButton.copyWith(
                      color: AppColors.textAccent,
                    )
                  : AppTextStyles.captionMicro,
            ),
            AppSpacing.hXs,
            const Icon(
              Icons.add_circle_rounded,
              size: 20,
              color: AppColors.accentPrimary,
            ),
          ],
        ),
      ),
    );
  }
}
