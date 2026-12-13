import 'package:material_ui/material_ui.dart';

import '../constants/app_assets.dart';
import 'tipido_icon.dart';
import 'tipido_secondary_button.dart';

class HamburgerMenuButton extends StatelessWidget {
  const HamburgerMenuButton({
    super.key,
    required this.onPressed,
  });

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return TipidoIconButton(
      tooltip: 'Open navigation menu',
      icon: const TipidoIcon(
        AppAssets.iconMenu,
        size: 22,
      ),
      onPressed: onPressed,
    );
  }
}
