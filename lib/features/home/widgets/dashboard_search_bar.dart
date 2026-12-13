import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/tipido_icon.dart';
import '../../../core/widgets/tipido_text_field.dart';

class DashboardSearchBar extends StatelessWidget {
  const DashboardSearchBar({
    super.key,
    required this.controller,
    required this.onChanged,
    this.onClear,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback? onClear;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    return TipidoTextField(
      controller: controller,
      hintText: 'Search everyday essentials...',
      textInputAction: TextInputAction.search,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      prefixIcon: const TipidoIcon(
        AppAssets.iconSearch,
        size: TipidoIconSizes.sm,
        color: AppColors.textSecondary,
      ),
      suffixIcon: controller.text.isEmpty
          ? null
          : IconButton(
              tooltip: 'Clear search',
              onPressed: onClear,
              icon: const TipidoIcon(
                AppAssets.iconClose,
                size: TipidoIconSizes.sm,
                color: AppColors.textSecondary,
              ),
            ),
    );
  }
}
