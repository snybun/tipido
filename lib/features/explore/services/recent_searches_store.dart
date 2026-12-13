class RecentSearchesStore {
  RecentSearchesStore({
    this.maxEntries = 8,
    List<String>? initialSearches,
  }) : _searches = List<String>.from(initialSearches ?? const []);

  static final RecentSearchesStore instance = RecentSearchesStore();

  final int maxEntries;
  final List<String> _searches;

  List<String> get searches => List<String>.unmodifiable(_searches);

  void add(String rawQuery) {
    final trimmed = rawQuery.trim();
    if (trimmed.isEmpty) {
      return;
    }

    _searches.removeWhere(
      (existing) => existing.toLowerCase() == trimmed.toLowerCase(),
    );
    _searches.insert(0, trimmed);

    if (_searches.length > maxEntries) {
      _searches.removeRange(maxEntries, _searches.length);
    }
  }

  void remove(String query) {
    _searches.removeWhere(
      (existing) => existing.toLowerCase() == query.trim().toLowerCase(),
    );
  }

  void clear() {
    _searches.clear();
  }
}

