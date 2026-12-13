import '../../../core/constants/app_assets.dart';
import '../models/product.dart';
import '../models/product_category.dart';

/// Temporary sample catalog for Phase 05 product browsing and search.
/// All store listings and prices are static sample values, not live prices.
class SampleProductsData {
  SampleProductsData._();

  static const List<ProductCategory> categories = [
    ProductCategory(
      id: 'groceries',
      name: 'Groceries',
      tagline: 'Pantry staples',
      iconAsset: AppAssets.iconGroceries,
    ),
    ProductCategory(
      id: 'beverages',
      name: 'Beverages',
      tagline: 'Milk & drinks',
      iconAsset: AppAssets.iconDairy,
    ),
    ProductCategory(
      id: 'personal_care',
      name: 'Personal Care',
      tagline: 'Daily hygiene',
      iconAsset: AppAssets.iconPersonalCare,
    ),
    ProductCategory(
      id: 'household_essentials',
      name: 'Household Essentials',
      tagline: 'Home basics',
      iconAsset: AppAssets.iconHousehold,
    ),
    ProductCategory(
      id: 'school_supplies',
      name: 'School Supplies',
      tagline: 'Study tools',
      iconAsset: AppAssets.iconSchoolSupplies,
    ),
    ProductCategory(
      id: 'food_snacks',
      name: 'Food and Snacks',
      tagline: 'Quick bites',
      iconAsset: AppAssets.iconFoodBeverages,
    ),
    ProductCategory(
      id: 'cleaning_supplies',
      name: 'Cleaning Supplies',
      tagline: 'Kitchen & laundry',
      iconAsset: AppAssets.iconHomeCare,
    ),
  ];

  static const List<Product> products = [
    // Groceries
    Product(
      id: 'cooking-oil-1l',
      name: '1 Liter Cooking Oil',
      brand: 'Golden Harvest',
      unit: '1 L bottle',
      description:
          'Refined vegetable cooking oil suited for everyday frying, sauteing, and household meal prep.',
      categoryId: 'groceries',
      imageAsset: AppAssets.productCookingOil,
      alternativeIds: ['value-palm-oil-1l'],
      offers: [
        StorePriceOffer(
          storeName: 'Sample Store C',
          branchLabel: 'Central Market',
          distanceKm: 0.4,
          samplePrice: 89,
        ),
        StorePriceOffer(
          storeName: 'Sample Store A',
          branchLabel: 'North Plaza',
          distanceKm: 0.9,
          samplePrice: 96,
        ),
        StorePriceOffer(
          storeName: 'Sample Store B',
          branchLabel: 'West Avenue',
          distanceKm: 1.3,
          samplePrice: 102,
        ),
      ],
    ),
    Product(
      id: 'value-palm-oil-1l',
      name: 'Everyday Palm Oil (1L)',
      brand: 'Tipid Choice',
      unit: '1 L pouch',
      description:
          'Budget-friendly refill pouch cooking oil with neutral taste for daily family cooking.',
      categoryId: 'groceries',
      imageAsset: AppAssets.productCookingOil,
      alternativeIds: ['cooking-oil-1l'],
      offers: [
        StorePriceOffer(
          storeName: 'Sample Store C',
          branchLabel: 'Central Market',
          distanceKm: 0.4,
          samplePrice: 74,
        ),
        StorePriceOffer(
          storeName: 'Sample Store A',
          branchLabel: 'North Plaza',
          distanceKm: 0.9,
          samplePrice: 81,
        ),
      ],
    ),
    Product(
      id: 'jasmine-rice-5kg',
      name: 'Jasmine Rice (5 kg)',
      brand: 'Sunfield Grains',
      unit: '5 kg sack',
      description:
          'Aromatic long-grain white jasmine rice that cooks soft and fluffy for daily meals.',
      categoryId: 'groceries',
      imageAsset: AppAssets.productRice,
      alternativeIds: ['dinorado-value-rice-5kg'],
      offers: [
        StorePriceOffer(
          storeName: 'Sample Store A',
          branchLabel: 'North Plaza',
          distanceKm: 0.9,
          samplePrice: 245,
        ),
        StorePriceOffer(
          storeName: 'Sample Store C',
          branchLabel: 'Central Market',
          distanceKm: 0.4,
          samplePrice: 262,
        ),
        StorePriceOffer(
          storeName: 'Sample Store B',
          branchLabel: 'West Avenue',
          distanceKm: 1.3,
          samplePrice: 280,
        ),
      ],
    ),
    Product(
      id: 'dinorado-value-rice-5kg',
      name: 'Regular Milled Rice (5 kg)',
      brand: 'Bayan Grains',
      unit: '5 kg sack',
      description:
          'Economical well-milled white rice designed to stretch weekly household food budgets.',
      categoryId: 'groceries',
      imageAsset: AppAssets.productRice,
      alternativeIds: ['jasmine-rice-5kg'],
      offers: [
        StorePriceOffer(
          storeName: 'Sample Store C',
          branchLabel: 'Central Market',
          distanceKm: 0.4,
          samplePrice: 215,
        ),
        StorePriceOffer(
          storeName: 'Sample Store A',
          branchLabel: 'North Plaza',
          distanceKm: 0.9,
          samplePrice: 228,
        ),
      ],
    ),

    // Beverages
    Product(
      id: 'fresh-milk-1l',
      name: 'Fresh Milk 1L',
      brand: 'Meadow Pure',
      unit: '1 L carton',
      description:
          'Full-cream pasteurized UHT milk ideal for breakfast cereal, coffee, and baking.',
      categoryId: 'beverages',
      imageAsset: AppAssets.productBeverage,
      alternativeIds: ['family-milk-1l'],
      offers: [
        StorePriceOffer(
          storeName: 'Sample Store C',
          branchLabel: 'Central Market',
          distanceKm: 0.4,
          samplePrice: 78,
        ),
        StorePriceOffer(
          storeName: 'Sample Store A',
          branchLabel: 'North Plaza',
          distanceKm: 0.9,
          samplePrice: 88,
        ),
        StorePriceOffer(
          storeName: 'Sample Store B',
          branchLabel: 'West Avenue',
          distanceKm: 1.3,
          samplePrice: 96,
        ),
      ],
    ),
    Product(
      id: 'family-milk-1l',
      name: 'Fortified Everyday Milk 1L',
      brand: 'Daily Farm',
      unit: '1 L carton',
      description:
          'Calcium-fortified milk alternative priced lower for regular household consumption.',
      categoryId: 'beverages',
      imageAsset: AppAssets.productBeverage,
      alternativeIds: ['fresh-milk-1l'],
      offers: [
        StorePriceOffer(
          storeName: 'Sample Store A',
          branchLabel: 'North Plaza',
          distanceKm: 0.9,
          samplePrice: 66,
        ),
        StorePriceOffer(
          storeName: 'Sample Store C',
          branchLabel: 'Central Market',
          distanceKm: 0.4,
          samplePrice: 72,
        ),
      ],
    ),

    // Personal Care
    Product(
      id: 'botanical-shampoo-400ml',
      name: 'Botanical Shampoo 400ml',
      brand: 'Verde Care',
      unit: '400 ml bottle',
      description:
          'Gentle everyday cleansing shampoo formulated for smooth, manageable hair.',
      categoryId: 'personal_care',
      imageAsset: AppAssets.productPersonalCare,
      alternativeIds: ['daily-clean-shampoo-400ml'],
      offers: [
        StorePriceOffer(
          storeName: 'Sample Store B',
          branchLabel: 'West Avenue',
          distanceKm: 1.3,
          samplePrice: 148,
        ),
        StorePriceOffer(
          storeName: 'Sample Store A',
          branchLabel: 'North Plaza',
          distanceKm: 0.9,
          samplePrice: 165,
        ),
      ],
    ),
    Product(
      id: 'daily-clean-shampoo-400ml',
      name: 'Daily Fresh Shampoo 400ml',
      brand: 'Simply Clean',
      unit: '400 ml bottle',
      description:
          'Value-pack mild shampoo with fresh herbal scent for budget-conscious households.',
      categoryId: 'personal_care',
      imageAsset: AppAssets.productPersonalCare,
      alternativeIds: ['botanical-shampoo-400ml'],
      offers: [
        StorePriceOffer(
          storeName: 'Sample Store C',
          branchLabel: 'Central Market',
          distanceKm: 0.4,
          samplePrice: 112,
        ),
        StorePriceOffer(
          storeName: 'Sample Store B',
          branchLabel: 'West Avenue',
          distanceKm: 1.3,
          samplePrice: 124,
        ),
      ],
    ),

    // Household Essentials
    Product(
      id: 'bathroom-tissue-12pack',
      name: 'Soft Bathroom Tissue (12 Rolls)',
      brand: 'CloudSoft',
      unit: '12 rolls',
      description:
          'Three-ply unscented bathroom tissue pack designed for dependable home stock-ups.',
      categoryId: 'household_essentials',
      imageAsset: AppAssets.productHousehold,
      alternativeIds: ['value-tissue-12pack'],
      offers: [
        StorePriceOffer(
          storeName: 'Sample Store A',
          branchLabel: 'North Plaza',
          distanceKm: 0.9,
          samplePrice: 158,
        ),
        StorePriceOffer(
          storeName: 'Sample Store B',
          branchLabel: 'West Avenue',
          distanceKm: 1.3,
          samplePrice: 176,
        ),
      ],
    ),
    Product(
      id: 'value-tissue-12pack',
      name: 'Everyday Tissue Pack (12 Rolls)',
      brand: 'HomeSaver',
      unit: '12 rolls',
      description:
          'Affordable two-ply bathroom tissue bundle offering strong value per roll.',
      categoryId: 'household_essentials',
      imageAsset: AppAssets.productHousehold,
      alternativeIds: ['bathroom-tissue-12pack'],
      offers: [
        StorePriceOffer(
          storeName: 'Sample Store C',
          branchLabel: 'Central Market',
          distanceKm: 0.4,
          samplePrice: 125,
        ),
        StorePriceOffer(
          storeName: 'Sample Store A',
          branchLabel: 'North Plaza',
          distanceKm: 0.9,
          samplePrice: 135,
        ),
      ],
    ),

    // School Supplies
    Product(
      id: 'spiral-notebooks-5pack',
      name: 'Spiral Notebooks (5-Pack)',
      brand: 'Campus Pro',
      unit: '5 notebooks · 80 leaves',
      description:
          'Ruled 80-leaf spiral notebooks with durable covers for school notes and homework.',
      categoryId: 'school_supplies',
      imageAsset: AppAssets.productSchool,
      alternativeIds: ['composition-notebooks-5pack'],
      offers: [
        StorePriceOffer(
          storeName: 'Sample Store B',
          branchLabel: 'West Avenue',
          distanceKm: 1.3,
          samplePrice: 135,
        ),
        StorePriceOffer(
          storeName: 'Sample Store A',
          branchLabel: 'North Plaza',
          distanceKm: 0.9,
          samplePrice: 149,
        ),
      ],
    ),
    Product(
      id: 'composition-notebooks-5pack',
      name: 'Student Notebooks (5-Pack)',
      brand: 'StudyValue',
      unit: '5 notebooks · 80 leaves',
      description:
          'Budget-friendly stitched student notebooks with smooth lined pages for classwork.',
      categoryId: 'school_supplies',
      imageAsset: AppAssets.productSchool,
      alternativeIds: ['spiral-notebooks-5pack'],
      offers: [
        StorePriceOffer(
          storeName: 'Sample Store C',
          branchLabel: 'Central Market',
          distanceKm: 0.4,
          samplePrice: 98,
        ),
        StorePriceOffer(
          storeName: 'Sample Store B',
          branchLabel: 'West Avenue',
          distanceKm: 1.3,
          samplePrice: 108,
        ),
      ],
    ),

    // Food and Snacks
    Product(
      id: 'whole-wheat-loaf',
      name: 'Whole Wheat Bread Loaf',
      brand: 'Hearth Bake',
      unit: '600 g loaf',
      description:
          'Soft sliced whole-wheat loaf great for quick sandwiches and weekday breakfasts.',
      categoryId: 'food_snacks',
      imageAsset: AppAssets.productSnack,
      alternativeIds: ['classic-slice-bread'],
      offers: [
        StorePriceOffer(
          storeName: 'Sample Store A',
          branchLabel: 'North Plaza',
          distanceKm: 0.9,
          samplePrice: 74,
        ),
        StorePriceOffer(
          storeName: 'Sample Store B',
          branchLabel: 'West Avenue',
          distanceKm: 1.3,
          samplePrice: 82,
        ),
      ],
    ),
    Product(
      id: 'classic-slice-bread',
      name: 'Classic Sliced Bread',
      brand: 'Morning Bake',
      unit: '600 g loaf',
      description:
          'Everyday bakery loaf priced lower for affordable school lunches and snacks.',
      categoryId: 'food_snacks',
      imageAsset: AppAssets.productSnack,
      alternativeIds: ['whole-wheat-loaf'],
      offers: [
        StorePriceOffer(
          storeName: 'Sample Store C',
          branchLabel: 'Central Market',
          distanceKm: 0.4,
          samplePrice: 58,
        ),
        StorePriceOffer(
          storeName: 'Sample Store A',
          branchLabel: 'North Plaza',
          distanceKm: 0.9,
          samplePrice: 63,
        ),
      ],
    ),

    // Cleaning Supplies
    Product(
      id: 'dish-liquid-500ml',
      name: 'Dish Liquid 500ml',
      brand: 'Sparkle Lemon',
      unit: '500 ml bottle',
      description:
          'Concentrated grease-cutting dishwashing liquid with a light citrus scent.',
      categoryId: 'cleaning_supplies',
      imageAsset: AppAssets.productCleaning,
      alternativeIds: ['dish-refill-500ml'],
      offers: [
        StorePriceOffer(
          storeName: 'Sample Store A',
          branchLabel: 'North Plaza',
          distanceKm: 0.9,
          samplePrice: 64,
        ),
        StorePriceOffer(
          storeName: 'Sample Store C',
          branchLabel: 'Central Market',
          distanceKm: 0.4,
          samplePrice: 72,
        ),
        StorePriceOffer(
          storeName: 'Sample Store B',
          branchLabel: 'West Avenue',
          distanceKm: 1.3,
          samplePrice: 78,
        ),
      ],
    ),
    Product(
      id: 'dish-refill-500ml',
      name: 'Dishwashing Refill 500ml',
      brand: 'EcoClean Saver',
      unit: '500 ml refill pouch',
      description:
          'Cost-saving dishwashing liquid refill pouch that cuts packaging cost and lowers spend.',
      categoryId: 'cleaning_supplies',
      imageAsset: AppAssets.productCleaning,
      alternativeIds: ['dish-liquid-500ml'],
      offers: [
        StorePriceOffer(
          storeName: 'Sample Store C',
          branchLabel: 'Central Market',
          distanceKm: 0.4,
          samplePrice: 49,
        ),
        StorePriceOffer(
          storeName: 'Sample Store A',
          branchLabel: 'North Plaza',
          distanceKm: 0.9,
          samplePrice: 54,
        ),
      ],
    ),
  ];

  static ProductCategory? categoryById(String id) {
    for (final category in categories) {
      if (category.id == id) {
        return category;
      }
    }
    return null;
  }

  static int productCountForCategory(String categoryId) {
    return products.where((product) => product.categoryId == categoryId).length;
  }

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

