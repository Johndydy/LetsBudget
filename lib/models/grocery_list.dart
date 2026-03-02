import 'grocery_item.dart';

class GroceryList {
  final String id;
  final String name;
  final DateTime date;
  final List<GroceryItem> items;
  final double budget;

  const GroceryList({
    required this.id,
    required this.name,
    required this.date,
    required this.items,
    required this.budget,
  });

  GroceryList copyWith({
    String? id,
    String? name,
    DateTime? date,
    List<GroceryItem>? items,
    double? budget,
  }) {
    return GroceryList(
      id: id ?? this.id,
      name: name ?? this.name,
      date: date ?? this.date,
      items: items ?? this.items,
      budget: budget ?? this.budget,
    );
  }

  double get totalSpent => items.fold(0, (s, i) => s + i.price * i.quantity);
  double get boughtTotal =>
      items.where((i) => i.bought).fold(0, (s, i) => s + i.price * i.quantity);

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'date': date.toIso8601String(),
    'items': items.map((i) => i.toJson()).toList(),
    'budget': budget,
  };

  factory GroceryList.fromJson(Map<String, dynamic> json) => GroceryList(
    id: json['id'] as String,
    name: json['name'] as String,
    date: DateTime.parse(json['date'] as String),
    items: (json['items'] as List)
        .map((i) => GroceryItem.fromJson(i as Map<String, dynamic>))
        .toList(),
    budget: (json['budget'] as num).toDouble(),
  );
}
