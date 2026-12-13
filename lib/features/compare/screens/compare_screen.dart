import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/hamburger_menu_button.dart';
import '../../../core/widgets/tipido_icon.dart';
import '../../../core/widgets/tipido_navigation_drawer.dart';
import '../../../core/widgets/tipido_secondary_button.dart';

class CompareScreen extends StatefulWidget {
  const CompareScreen({
    super.key,
    this.initialProductId,
  });

  final String? initialProductId;

  @override
  State<CompareScreen> createState() => _CompareScreenState();
}

class _CompareScreenState extends State<CompareScreen> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  bool _isSaved = false;

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.of(context).canPop();

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.bgPrimary,
      drawer: const TipidoNavigationDrawer(currentRoute: AppRoutes.compare),
      body: SafeArea(
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.lg,
            AppSpacing.xl,
            AppSpacing.xxl,
          ),
          children: [
            Row(
              children: [
                HamburgerMenuButton(
                  onPressed: () => _scaffoldKey.currentState?.openDrawer(),
                ),
                if (canPop) ...[
                  AppSpacing.hXs,
                  TipidoIconButton(
                    tooltip: 'Back',
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 18,
                    ),
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                ],
                const Expanded(
                  child: Text(
                    'Compare Prices',
                    style: AppTextStyles.heading3,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                TipidoIconButton(
                  tooltip: _isSaved ? 'Remove from saved' : 'Save product',
                  icon: TipidoIcon(
                    AppAssets.iconSaved,
                    size: 20,
                    color: _isSaved
                        ? AppColors.accentPrimary
                        : AppColors.textPrimary,
                  ),
                  onPressed: () {
                    setState(() => _isSaved = !_isSaved);
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
