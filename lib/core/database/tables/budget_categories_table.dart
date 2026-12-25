import 'package:drift/drift.dart';

import 'budgets_table.dart';
import 'categories_table.dart';

@TableIndex(
  name: 'idx_budget_categories_budget_id',
  columns: {#budgetId},
)
@TableIndex(
  name: 'idx_budget_categories_category_id',
  columns: {#categoryId},
)
class BudgetCategories extends Table {
  IntColumn get budgetId => integer().references(
        Budgets,
        #id,
        onDelete: KeyAction.cascade,
      )();
  IntColumn get categoryId => integer().references(Categories, #id)();

  @override
  Set<Column<Object>> get primaryKey => {budgetId, categoryId};
}
