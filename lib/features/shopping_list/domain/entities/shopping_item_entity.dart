class ShoppingItemEntity {
  const ShoppingItemEntity({
    required this.id,
    required this.listName,
    required this.name,
    required this.estimatedPrice,
    required this.quantity,
    required this.isChecked,
    required this.createdAt,
  });

  final int id;
  final String listName;
  final String name;
  final int estimatedPrice;
  final int quantity;
  final bool isChecked;
  final DateTime createdAt;

  int get subtotal => estimatedPrice * quantity;
}

class ShoppingListTotals {
  const ShoppingListTotals({
    required this.totalItems,
    required this.checkedItems,
    required this.checkedTotal,
    required this.estimatedAllTotal,
  });

  final int totalItems;
  final int checkedItems;
  final int checkedTotal;
  final int estimatedAllTotal;

  static ShoppingListTotals fromItems(List<ShoppingItemEntity> items) {
    var checkedCount = 0;
    var checkedSum = 0;
    var allSum = 0;
    for (final item in items) {
      allSum += item.subtotal;
      if (item.isChecked) {
        checkedCount++;
        checkedSum += item.subtotal;
      }
    }
    return ShoppingListTotals(
      totalItems: items.length,
      checkedItems: checkedCount,
      checkedTotal: checkedSum,
      estimatedAllTotal: allSum,
    );
  }
}
