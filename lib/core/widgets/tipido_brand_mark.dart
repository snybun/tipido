import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../constants/app_assets.dart';
import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_shadows.dart';

class TipidoBrandMark extends StatelessWidget {
  const TipidoBrandMark({
    super.key,
    this.size = 84,
    this.glyphSize = 44,
    this.borderRadius = AppRadius.xl,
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
        boxShadow: AppShadows.buttonAccent,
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
