/// Pure Dart spending mood enum stored as nullable text in Drift.
enum SpendingMood {
  happy('happy', 'Senang'),
  hungry('hungry', 'Lapar'),
  impulsive('impulsive', 'Lapar Mata'),
  needed('needed', 'Butuh');

  const SpendingMood(this.storageKey, this.label);

  final String storageKey;
  final String label;

  static SpendingMood? fromKey(String? key) {
    if (key == null || key.isEmpty) return null;
    for (final mood in values) {
      if (mood.storageKey == key) return mood;
    }
    return null;
  }
}
