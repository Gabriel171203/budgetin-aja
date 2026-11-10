
import 'app_database.dart';

/// Kategori default untuk user baru — PRD §22.
class DefaultCategory {
  const DefaultCategory(this.name, this.type, this.icon, this.colorIndex);

  final String name;
  final CategoryType type;
  final String icon;
  final int colorIndex;
}

const List<DefaultCategory> kDefaultExpenseCategories = <DefaultCategory>[
  // Food
  DefaultCategory('Makan', CategoryType.expense, 'restaurant', 0),
  DefaultCategory('Minuman', CategoryType.expense, 'local_cafe', 0),
  DefaultCategory('Snack', CategoryType.expense, 'cookie', 0),
  DefaultCategory('Nongkrong', CategoryType.expense, 'groups', 0),
  // Transportation
  DefaultCategory('Bus', CategoryType.expense, 'directions_bus', 1),
  DefaultCategory('Motor', CategoryType.expense, 'motorcycle', 1),
  DefaultCategory('Ojek online', CategoryType.expense, 'two_wheeler', 1),
  DefaultCategory('Bensin', CategoryType.expense, 'local_gas_station', 1),
  // Education
  DefaultCategory('Buku', CategoryType.expense, 'menu_book', 2),
  DefaultCategory('Fotocopy', CategoryType.expense, 'copy_all', 2),
  DefaultCategory('Printing', CategoryType.expense, 'print', 2),
  DefaultCategory('Course', CategoryType.expense, 'school', 2),
  DefaultCategory('Software', CategoryType.expense, 'apps', 2),
  // Bills
  DefaultCategory('Internet', CategoryType.expense, 'wifi', 3),
  DefaultCategory('Pulsa', CategoryType.expense, 'phone_iphone', 3),
  DefaultCategory('Subscription', CategoryType.expense, 'subscriptions', 3),
  // Lifestyle
  DefaultCategory('Entertainment', CategoryType.expense, 'movie', 4),
  DefaultCategory('Shopping', CategoryType.expense, 'shopping_bag', 4),
  DefaultCategory('Hobby', CategoryType.expense, 'palette', 4),
  // Housing
  DefaultCategory('Kos', CategoryType.expense, 'home', 5),
  DefaultCategory('Listrik', CategoryType.expense, 'bolt', 5),
  DefaultCategory('Air', CategoryType.expense, 'water_drop', 5),
  // Others
  DefaultCategory('Gift', CategoryType.expense, 'redeem', 6),
  DefaultCategory('Emergency', CategoryType.expense, 'warning', 6),
  DefaultCategory('Other', CategoryType.expense, 'category', 6),
];

const List<DefaultCategory> kDefaultIncomeCategories = <DefaultCategory>[
  DefaultCategory('Uang bulanan', CategoryType.income, 'payments', 7),
  DefaultCategory('Beasiswa', CategoryType.income, 'school', 7),
  DefaultCategory('Freelance', CategoryType.income, 'laptop', 7),
  DefaultCategory('Part-time', CategoryType.income, 'work', 7),
  DefaultCategory('Bisnis', CategoryType.income, 'storefront', 7),
  DefaultCategory('Pemasukan lain', CategoryType.income, 'add_circle', 6),
];

final List<DefaultCategory> kAllDefaultCategories =
    <DefaultCategory>[...kDefaultExpenseCategories, ...kDefaultIncomeCategories];

/// Shortcut kategori untuk Quick Add (PRD §23).
const List<String> kQuickCategoryShortcuts = <String>[
  'Makan',
  'Minuman',
  'Transport',
  'Kuliah',
  'Belanja',
];
