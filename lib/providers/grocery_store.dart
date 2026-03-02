import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/grocery_item.dart';
import '../models/grocery_list.dart';
import '../models/suggestions.dart';

const _uuid = Uuid();

class GroceryStore extends ChangeNotifier {
  List<GroceryList> _lists = [];
  List<GroceryList> _recentLists = [];
  String? _activeListId;
  String _currency = 'USD';
  bool _darkMode = false;
  List<SuggestionItem> _customItems = [];

  List<GroceryList> get lists => _lists;
  List<GroceryList> get recentLists => _recentLists;
  String? get activeListId => _activeListId;
  String get currency => _currency;
  bool get darkMode => _darkMode;

  GroceryList? get activeList {
    if (_activeListId == null) return null;
    try {
      return _lists.firstWhere((l) => l.id == _activeListId);
    } catch (_) {
      return null;
    }
  }

  List<SuggestionItem> get allSuggestions => [
    ...kDefaultSuggestions,
    ..._customItems,
  ];

  String get currencySymbol {
    const symbols = {
      'USD': '\$',
      'EUR': '€',
      'GBP': '£',
      'PHP': '₱',
      'JPY': '¥',
      'INR': '₹',
      'AUD': 'A\$',
      'CAD': 'C\$',
      'KRW': '₩',
      'MYR': 'RM',
    };
    return symbols[_currency] ?? '\$';
  }

  String formatAmount(double amount) =>
      '$currencySymbol${amount.toStringAsFixed(2)}';

  double get boughtTotal => activeList?.boughtTotal ?? 0;
  double get totalSpent => activeList?.totalSpent ?? 0;

  GroceryStore() {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();

    // Load currency
    _currency = prefs.getString('grocery-currency') ?? 'USD';
    _darkMode = prefs.getBool('grocery-dark-mode') ?? false;

    // Load custom items
    final customRaw = prefs.getString('grocery-custom-items');
    if (customRaw != null) {
      try {
        final list = jsonDecode(customRaw) as List;
        _customItems = list
            .map((e) => SuggestionItem.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {}
    }

    // Load grocery data
    final raw = prefs.getString('grocery-app-data');
    if (raw != null) {
      try {
        final data = jsonDecode(raw) as Map<String, dynamic>;
        _lists = (data['lists'] as List? ?? [])
            .map((e) => GroceryList.fromJson(e as Map<String, dynamic>))
            .toList();
        _recentLists = (data['recentLists'] as List? ?? [])
            .map((e) => GroceryList.fromJson(e as Map<String, dynamic>))
            .toList();
        _activeListId = data['activeListId'] as String?;
      } catch (_) {
        _initDemo();
      }
    } else {
      _initDemo();
    }
    notifyListeners();
  }

  void _initDemo() {
    final demo = GroceryList(
      id: 'demo1',
      name: 'Last Week',
      date: DateTime.now().subtract(const Duration(days: 7)),
      items: [
        GroceryItem(
          id: 'd1',
          name: 'Milk',
          quantity: 2,
          unit: 'L',
          price: 3.5,
          bought: true,
        ),
        GroceryItem(
          id: 'd2',
          name: 'Bread',
          quantity: 1,
          unit: 'pcs',
          price: 2.8,
          bought: true,
        ),
        GroceryItem(
          id: 'd3',
          name: 'Eggs',
          quantity: 1,
          unit: 'dozen',
          price: 4.2,
          bought: true,
        ),
        GroceryItem(
          id: 'd4',
          name: 'Chicken Breast',
          quantity: 1,
          unit: 'kg',
          price: 8.9,
          bought: true,
        ),
        GroceryItem(
          id: 'd5',
          name: 'Tomatoes',
          quantity: 6,
          unit: 'pcs',
          price: 3.0,
          bought: true,
        ),
      ],
      budget: 50,
    );
    _recentLists = [demo];
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    final data = {
      'lists': _lists.map((l) => l.toJson()).toList(),
      'recentLists': _recentLists.map((l) => l.toJson()).toList(),
      'activeListId': _activeListId,
    };
    await prefs.setString('grocery-app-data', jsonEncode(data));
  }

  Future<void> _saveCustomItems() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'grocery-custom-items',
      jsonEncode(_customItems.map((e) => e.toJson()).toList()),
    );
  }

  // ---- CRUD ----

  String createList(String name) {
    final id = _uuid.v4();
    _lists = [
      ..._lists,
      GroceryList(
        id: id,
        name: name,
        date: DateTime.now(),
        items: [],
        budget: 100,
      ),
    ];
    _save();
    notifyListeners();
    return id;
  }

  void deleteList(String id) {
    _lists = _lists.where((l) => l.id != id).toList();
    if (_activeListId == id) _activeListId = null;
    _save();
    notifyListeners();
  }

  void renameList(String id, String name) {
    _lists = _lists
        .map((l) => l.id == id ? l.copyWith(name: name) : l)
        .toList();
    _save();
    notifyListeners();
  }

  void setActiveList(String id) {
    _activeListId = id;
    _save();
    notifyListeners();
  }

  void addItem(GroceryItem item) {
    _lists = _lists.map((l) {
      if (l.id != _activeListId) return l;
      return l.copyWith(items: [...l.items, item]);
    }).toList();
    _save();
    notifyListeners();
  }

  void toggleBought(String itemId) {
    _lists = _lists.map((l) {
      if (l.id != _activeListId) return l;
      return l.copyWith(
        items: l.items
            .map((i) => i.id == itemId ? i.copyWith(bought: !i.bought) : i)
            .toList(),
      );
    }).toList();
    _save();
    notifyListeners();
  }

  void removeItem(String itemId) {
    _lists = _lists.map((l) {
      if (l.id != _activeListId) return l;
      return l.copyWith(items: l.items.where((i) => i.id != itemId).toList());
    }).toList();
    _save();
    notifyListeners();
  }

  void updateItem(String itemId, GroceryItem updated) {
    _lists = _lists.map((l) {
      if (l.id != _activeListId) return l;
      return l.copyWith(
        items: l.items.map((i) => i.id == itemId ? updated : i).toList(),
      );
    }).toList();
    _save();
    notifyListeners();
  }

  void setBudget(double budget) {
    _lists = _lists.map((l) {
      if (l.id != _activeListId) return l;
      return l.copyWith(budget: budget);
    }).toList();
    _save();
    notifyListeners();
  }

  void finishShopping() {
    final list = activeList;
    if (list == null) return;
    _recentLists = [list.copyWith(date: DateTime.now()), ..._recentLists];
    _lists = _lists.where((l) => l.id != _activeListId).toList();
    _activeListId = null;
    _save();
    notifyListeners();
  }

  void importToList(String listId, List<GroceryItem> items, {double? budget}) {
    _lists = _lists.map((l) {
      if (l.id != listId) return l;
      return l.copyWith(
        items: [...l.items, ...items],
        budget: budget ?? l.budget,
      );
    }).toList();
    _save();
    notifyListeners();
  }

  String? reGroceryList(String recentListId) {
    try {
      final recent = _recentLists.firstWhere((l) => l.id == recentListId);
      final newId = _uuid.v4();
      final newItems = recent.items
          .map((i) => i.copyWith(id: _uuid.v4(), bought: false))
          .toList();
      final newList = GroceryList(
        id: newId,
        name: '${recent.name} (Copy)',
        date: DateTime.now(),
        items: newItems,
        budget: recent.budget,
      );
      _lists = [..._lists, newList];
      _activeListId = newId;
      _save();
      notifyListeners();
      return newId;
    } catch (_) {
      return null;
    }
  }

  void updateListItems(String listId, List<GroceryItem> items) {
    _lists = _lists.map((l) {
      if (l.id != listId) return l;
      return l.copyWith(items: items);
    }).toList();
    _save();
    notifyListeners();
  }

  void setCurrency(String code) {
    _currency = code;
    SharedPreferences.getInstance().then(
      (p) => p.setString('grocery-currency', code),
    );
    notifyListeners();
  }

  void setDarkMode(bool value) {
    _darkMode = value;
    SharedPreferences.getInstance().then(
      (p) => p.setBool('grocery-dark-mode', value),
    );
    notifyListeners();
  }

  void saveCustomItem(SuggestionItem item) {
    final exists = _customItems.any(
      (e) => e.name.toLowerCase() == item.name.toLowerCase(),
    );
    if (!exists) {
      _customItems = [..._customItems, item];
      _saveCustomItems();
      notifyListeners();
    }
  }

  Future<void> clearAllData() async {
    _lists = [];
    _recentLists = [];
    _activeListId = null;
    _customItems = [];
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('grocery-app-data');
    await prefs.remove('grocery-custom-items');
    notifyListeners();
  }
}
