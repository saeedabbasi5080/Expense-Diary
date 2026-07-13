/// Emoji icons grouped like expense apps (Wallet, Spendee, YNAB).
abstract final class CategoryIconGroups {
  static const groups = <String, List<String>>{
    'غذا و نوشیدنی': ['🍔', '🍕', '☕', '🍎', '🍰'],
    'حمل و نقل': ['🚗', '🚌', '✈️', '⛽'],
    'خرید و مالی': ['🛍', '🛒', '💳', '🏦', '💼'],
    'خانه و قبض': ['🏠', '🧾', '💡', '🔧', '🧹'],
    'سلامت و ورزش': ['💊', '🏥', '🏋️', '💪'],
    'تفریح': ['🎮', '🎬', '🎵', '🎨', '🎯'],
    'آموزش': ['📚', '🎓'],
    'شخصی': ['🎁', '👕', '💇', '🐾', '🧸', '🍼'],
    'متفرقه': ['📦', '📱', '🌐', '🌿'],
  };

  static List<String> get all =>
      groups.values.expand((icons) => icons).toList(growable: false);
}
