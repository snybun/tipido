import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

class TipidoIconSizes {
  TipidoIconSizes._();

  static const double sm = 18;
  static const double md = 24;
  static const double lg = 28;
}

class TipidoIcon extends StatelessWidget {
  const TipidoIcon(
    this.assetPath, {
    super.key,
    this.size = TipidoIconSizes.md,
    this.color = AppColors.textPrimary,
    this.semanticLabel,
  });

  final String assetPath;
  final double size;
  final Color? color;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      assetPath,
      width: size,
      height: size,
      semanticsLabel: semanticLabel,
      colorFilter: color == null
          ? null
          : ColorFilter.mode(color!, BlendMode.srcIn),
    );
  }
}
