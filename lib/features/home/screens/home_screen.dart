import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../auth/services/auth_service.dart';
import '../data/sample_dashboard_data.dart';
import '../widgets/budget_overview_card.dart';
import '../widgets/dashboard_header.dart';
import '../widgets/dashboard_search_bar.dart';
import '../widgets/spending_summary_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _handleSearchChanged(String value) {
    setState(() {
      _searchQuery = value.trim();
    });
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthServiceScope.of(context).currentUser;

    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.lg,
            AppSpacing.xl,
            AppSpacing.xxl,
          ),
          children: [
            DashboardHeader(
              user: user,
              onNotificationsPressed: () {},
            ),
            AppSpacing.vMd,
            DashboardSearchBar(
              controller: _searchController,
              onChanged: _handleSearchChanged,
              onClear: _clearSearch,
            ),
            if (_searchQuery.isNotEmpty) ...[
              AppSpacing.vXs,
              Text(
                'Filtering sample items for "$_searchQuery"',
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ],
            AppSpacing.vMd,
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: BudgetOverviewCard(
                      summary: SampleDashboardData.budgetSummary,
                      onTap: () =>
                          Navigator.of(context).pushNamed(AppRoutes.budget),
                    ),
                  ),
                  AppSpacing.hSm,
                  Expanded(
                    child: SpendingSummaryCard(
                      summary: SampleDashboardData.budgetSummary,
                      onTap: () =>
                          Navigator.of(context).pushNamed(AppRoutes.expenses),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
