const List<String> kCategories = [
  'All',
  'Spices',
  'Fridge',
  'Snacks',
  'Instant',
  'Drinks',
  'Produce',
  'Meat',
];

const List<String> kUnits = [
  'pcs',
  'kg',
  'g',
  'L',
  'ml',
  'dozen',
  'pack',
  'bag',
  'bottle',
  'can',
  'box',
  'bunch',
  'lb',
  'oz',
];

class SuggestionItem {
  final String name;
  final String category;
  final String unit;
  final double price;

  const SuggestionItem({
    required this.name,
    required this.category,
    required this.unit,
    required this.price,
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'category': category,
    'unit': unit,
    'price': price,
  };

  factory SuggestionItem.fromJson(Map<String, dynamic> json) => SuggestionItem(
    name: json['name'] as String,
    category: json['category'] as String,
    unit: json['unit'] as String,
    price: (json['price'] as num).toDouble(),
  );
}

const List<SuggestionItem> kDefaultSuggestions = [
  SuggestionItem(name: 'Chicken', category: 'Meat', unit: 'kg', price: 5.0),
  SuggestionItem(name: 'Milk', category: 'Fridge', unit: 'L', price: 3.5),
  SuggestionItem(name: 'Soda', category: 'Drinks', unit: 'bottle', price: 1.5),
  SuggestionItem(name: 'Fish', category: 'Meat', unit: 'kg', price: 7.0),
  SuggestionItem(name: 'Water', category: 'Drinks', unit: 'bottle', price: 1.0),
  SuggestionItem(name: 'Beef', category: 'Meat', unit: 'kg', price: 9.0),
  SuggestionItem(name: 'Pork', category: 'Meat', unit: 'kg', price: 6.5),
  SuggestionItem(
    name: 'Noodles',
    category: 'Instant',
    unit: 'pack',
    price: 0.8,
  ),
  SuggestionItem(name: 'Garlic', category: 'Spices', unit: 'pcs', price: 0.5),
  SuggestionItem(name: 'Tomato', category: 'Produce', unit: 'pcs', price: 1.2),
  SuggestionItem(name: 'Onion', category: 'Spices', unit: 'pcs', price: 0.6),
  SuggestionItem(name: 'Rice', category: 'Instant', unit: 'kg', price: 2.5),
  SuggestionItem(name: 'Eggs', category: 'Fridge', unit: 'dozen', price: 4.2),
  SuggestionItem(name: 'Bread', category: 'Snacks', unit: 'pcs', price: 2.8),
  SuggestionItem(name: 'Butter', category: 'Fridge', unit: 'pcs', price: 3.0),
  SuggestionItem(name: 'Cheese', category: 'Fridge', unit: 'pcs', price: 4.5),
  SuggestionItem(name: 'Chips', category: 'Snacks', unit: 'pack', price: 2.0),
  SuggestionItem(name: 'Cookies', category: 'Snacks', unit: 'pack', price: 3.5),
  SuggestionItem(name: 'Pepper', category: 'Spices', unit: 'pcs', price: 0.4),
  SuggestionItem(name: 'Salt', category: 'Spices', unit: 'pcs', price: 0.8),
];
