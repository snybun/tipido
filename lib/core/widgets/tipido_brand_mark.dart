import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../constants/app_assets.dart';
import '../constants/app_constants.dart';
import '../theme/app_colors.dart';

class TipidoBrandMark extends StatelessWidget {
  const TipidoBrandMark({
    super.key,
    this.size = 84,
    this.glyphSize = 44,
    this.borderRadius = AppConstants.radiusXl,
  });

  final double size;
  final double glyphSize;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.accentPrimary,
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: const [
          BoxShadow(
            color: AppColors.accentShadowDark,
            offset: Offset(4, 6),
            blurRadius: 14,
          ),
          BoxShadow(
            color: AppColors.accentShadowLight,
            offset: Offset(-3, -3),
            blurRadius: 8,
          ),
        ],
      ),
      alignment: Alignment.center,
      child: SvgPicture.asset(
        AppAssets.brandGlyph,
        width: glyphSize,
        height: glyphSize,
      ),
    );
  }
}
