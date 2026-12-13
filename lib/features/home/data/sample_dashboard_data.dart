import '../../../core/constants/app_assets.dart';
import '../models/dashboard_models.dart';

/// Temporary sample data for the Home Dashboard layout preview.
/// Prices and savings shown here are static sample values, not live store data.
class SampleDashboardData {
  SampleDashboardData._();

  static const DashboardBudgetSummary budgetSummary = DashboardBudgetSummary(
    monthlySpent: 8420,
    monthlyLimit: 12000,
    totalSavings: 1340,
    savingsBadge: '+18% sample',
  );

  static const List<DashboardCategory> categories = [
    DashboardCategory(
      id: 'groceries',
      label: 'Groceries',
      iconAsset: AppAssets.iconGroceries,
    ),
    DashboardCategory(
      id: 'pantry',
      label: 'Pantry',
      iconAsset: AppAssets.iconPantry,
    ),
    DashboardCategory(
      id: 'dairy',
      label: 'Dairy',
      iconAsset: AppAssets.iconDairy,
    ),
    DashboardCategory(
      id: 'home_care',
      label: 'Home Care',
      iconAsset: AppAssets.iconHomeCare,
    ),
  ];

  static const List<DashboardProduct> featuredProducts = [
    DashboardProduct(
      id: 'cooking-oil-1l',
      name: '1L Cooking Oil',
      categoryId: 'pantry',
      samplePrice: 89,
      sampleSavings: 13,
      storeName: 'Sample Store C',
      storeCount: 3,
      iconAsset: AppAssets.iconPantry,
    ),
    DashboardProduct(
      id: 'jasmine-rice-5kg',
      name: 'Jasmine Rice (5 kg)',
      categoryId: 'groceries',
      samplePrice: 245,
      sampleSavings: 35,
      storeName: 'Sample Store A',
      storeCount: 4,
      iconAsset: AppAssets.iconGroceries,
    ),
    DashboardProduct(
      id: 'brown-eggs-12',
      name: 'Farm Eggs (12 pcs)',
      categoryId: 'groceries',
      samplePrice: 96,
      sampleSavings: 12,
      storeName: 'Sample Store B',
      storeCount: 3,
      iconAsset: AppAssets.iconGroceries,
    ),
  ];

  static const List<DashboardProduct> recentlyViewed = [
    DashboardProduct(
      id: 'recent-oil',
      name: '1L Cooking Oil',
      categoryId: 'pantry',
      samplePrice: 89,
      sampleSavings: 13,
      storeName: 'Sample Store C',
      storeCount: 3,
      iconAsset: AppAssets.iconPantry,
    ),
    DashboardProduct(
      id: 'recent-rice',
      name: 'Jasmine Rice (5 kg)',
      categoryId: 'groceries',
      samplePrice: 245,
      sampleSavings: 35,
      storeName: 'Sample Store A',
      storeCount: 4,
      iconAsset: AppAssets.iconGroceries,
    ),
  ];

  static const List<DashboardProduct> recommendedProducts = [
    DashboardProduct(
      id: 'fresh-milk-1l',
      name: 'Fresh Milk 1L',
      categoryId: 'dairy',
      samplePrice: 78,
      sampleSavings: 18,
      storeName: 'Sample Store C',
      storeCount: 3,
      iconAsset: AppAssets.iconDairy,
    ),
    DashboardProduct(
      id: 'dish-liquid-500ml',
      name: 'Dish Liquid 500ml',
      categoryId: 'home_care',
      samplePrice: 64,
      sampleSavings: 14,
      storeName: 'Sample Store A',
      storeCount: 3,
      iconAsset: AppAssets.iconHomeCare,
    ),
  ];

  static String formatPeso(double amount) {
    final whole = amount.round().toString();
    final buffer = StringBuffer();
    for (var i = 0; i < whole.length; i++) {
      final remaining = whole.length - i;
      if (i > 0 && remaining % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(whole[i]);
    }
    return '₱$buffer';
  }
}
