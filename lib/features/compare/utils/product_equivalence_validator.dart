import '../models/comparison_models.dart';

class EquivalenceResult {
  const EquivalenceResult({
    required this.matching,
    required this.excluded,
  });

  final List<StorePriceListing> matching;
  final List<StorePriceListing> excluded;
}

class ProductEquivalenceValidator {
  ProductEquivalenceValidator._();

  static final RegExp _measurementPattern = RegExp(
    r'^(\d+(?:\.\d+)?)\s*(ml|l|g|kg|pcs|pc|rolls|roll|pack)$',
  );

  static bool isEquivalent(ProductSpec target, ProductSpec candidate) {
    if (target.quantity != candidate.quantity) {
      return false;
    }
    if (_normalizeVariant(target.variant) !=
        _normalizeVariant(candidate.variant)) {
      return false;
    }
    return _normalizeSize(target.size) == _normalizeSize(candidate.size);
  }

  static EquivalenceResult partitionListings(ComparableProduct product) {
    final matching = <StorePriceListing>[];
    final excluded = <StorePriceListing>[];

    for (final listing in product.listings) {
      if (isEquivalent(product.spec, listing.spec)) {
        matching.add(listing);
      } else {
        excluded.add(listing);
      }
    }

    return EquivalenceResult(matching: matching, excluded: excluded);
  }

  static String _normalizeVariant(String value) {
    return value.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
  }

  static String _normalizeSize(String rawSize) {
    final cleaned = rawSize.trim().toLowerCase().replaceAll(
          RegExp(r'\s+'),
          ' ',
        );
    final match = _measurementPattern.firstMatch(cleaned);
    if (match == null) {
      return cleaned;
    }

    final amount = double.tryParse(match.group(1)!);
    final unit = match.group(2)!;
    if (amount == null) {
      return cleaned;
    }

    switch (unit) {
      case 'l':
        return '${(amount * 1000).round()}ml';
      case 'ml':
        return '${amount.round()}ml';
      case 'kg':
        return '${(amount * 1000).round()}g';
      case 'g':
        return '${amount.round()}g';
      case 'pc':
      case 'pcs':
        return '${amount.round()}pcs';
      case 'roll':
      case 'rolls':
        return '${amount.round()}rolls';
      default:
        return '${amount.round()}$unit';
    }
  }
}
