class DashboardBudgetSummary {
  const DashboardBudgetSummary({
    required this.monthlySpent,
    required this.monthlyLimit,
    required this.totalSavings,
    required this.savingsBadge,
  });

  final double monthlySpent;
  final double monthlyLimit;
  final double totalSavings;
  final String savingsBadge;

  double get usedRatio {
    if (monthlyLimit <= 0) {
      return 0;
    }
    return (monthlySpent / monthlyLimit).clamp(0.0, 1.0);
  }

  int get usedPercent => (usedRatio * 100).round();
}

class DashboardCategory {
  const DashboardCategory({
    required this.id,
    required this.label,
    required this.iconAsset,
  });

  final String id;
  final String label;
  final String iconAsset;
}

class DashboardProduct {
  const DashboardProduct({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.samplePrice,
    required this.sampleSavings,
    required this.storeName,
    required this.storeCount,
    required this.iconAsset,
  });

  final String id;
  final String name;
  final String categoryId;
  final double samplePrice;
  final double sampleSavings;
  final String storeName;
  final int storeCount;
  final String iconAsset;
}
