import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../models/grocery_item.dart';
import '../providers/grocery_store.dart';
import '../theme/app_theme.dart';
import '../widgets/shared.dart';
import 'quick_add_screen.dart';

const _uuid = Uuid();

class ListsScreen extends StatefulWidget {
  final VoidCallback Function(String listId) onGoShopping;
  const ListsScreen({super.key, required this.onGoShopping});

  @override
  State<ListsScreen> createState() => _ListsScreenState();
}

class _ListsScreenState extends State<ListsScreen> {
  String? _editingId;
  final _editCtrl = TextEditingController();
  // ignore: unused_field
  String? _importListId;
  String? _quickAddListId;
  String _quickAddListName = 'New List';

  @override
  void dispose() {
    _editCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<GroceryStore>();

    // Quick add screen overlay
    if (_quickAddListId != null) {
      return QuickAddScreen(
        listName: _quickAddListName,
        onBack: () {
          final list = store.lists
              .where((l) => l.id == _quickAddListId)
              .firstOrNull;
          if (list != null && list.items.isEmpty) {
            store.deleteList(_quickAddListId!);
          }
          setState(() => _quickAddListId = null);
        },
        onDone: (items) {
          final mapped = items
              .map(
                (i) => GroceryItem(
                  id: _uuid.v4(),
                  name: i.name,
                  quantity: 1.0,
                  unit: i.unit,
                  price: i.price,
                  bought: false,
                  category: i.category,
                ),
              )
              .toList();
          store.importToList(_quickAddListId!, mapped);
          setState(() => _quickAddListId = null);
        },
        onGoShopping: (items) {
          final listId = _quickAddListId!;
          final mapped = items
              .map(
                (i) => GroceryItem(
                  id: _uuid.v4(),
                  name: i.name,
                  quantity: 1.0,
                  unit: i.unit,
                  price: i.price,
                  bought: false,
                  category: i.category,
                ),
              )
              .toList();
          store.importToList(listId, mapped);
          store.setActiveList(listId);
          setState(() => _quickAddListId = null);
          widget.onGoShopping(listId)();
        },
      );
    }

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            children: [
              const ScreenHeader(label: 'Manage', title: 'My Lists'),
              // Create list button
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                child: GestureDetector(
                  onTap: () {
                    final id = store.createList('New List');
                    setState(() {
                      _quickAddListId = id;
                      _quickAddListName = 'New List';
                    });
                  },
                  child: Container(
                    width: double.infinity,
                    height: 52,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: context.primary.withValues(alpha: 0.4),
                        width: 2,
                        style: BorderStyle.solid,
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add, color: context.primary, size: 18),
                        const SizedBox(width: 8),
                        Text(
                          'New List',
                          style: GoogleFonts.plusJakartaSans(
                            color: context.primary,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ).animate().fadeIn().slideY(begin: 0.2, end: 0),
            ],
          ),
        ),

        // Active lists
        if (store.lists.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
              child: SectionLabel('Active Lists (${store.lists.length})'),
            ),
          ),
          SliverList(
            delegate: SliverChildBuilderDelegate((ctx, i) {
              final list = store.lists[i];
              return _ListCard(
                key: ValueKey(list.id),
                list: list,
                index: i,
                isEditing: _editingId == list.id,
                editCtrl: _editCtrl,
                onStartEdit: () {
                  _editCtrl.text = list.name;
                  setState(() => _editingId = list.id);
                },
                onSaveEdit: () {
                  if (_editCtrl.text.trim().isNotEmpty) {
                    store.renameList(list.id, _editCtrl.text.trim());
                  }
                  setState(() => _editingId = null);
                },
                onDelete: () => store.deleteList(list.id),
                onGoShopping: () {
                  store.setActiveList(list.id);
                  widget.onGoShopping(list.id)();
                },
                onImport: () async {
                  await _showImportSheet(context, store, list.id);
                },
                onEdit: () async {
                  await _showEditItemsSheet(context, store, list.id);
                },
              );
            }, childCount: store.lists.length),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 8)),
        ],

        // Recent lists
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 10),
            child: SectionLabel('Recent Lists'),
          ),
        ),
        if (store.recentLists.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Center(
                child: Text(
                  'No recent lists yet',
                  style: GoogleFonts.plusJakartaSans(
                    color: context.mutedFg,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
          ),
        SliverList(
          delegate: SliverChildBuilderDelegate((ctx, i) {
            final list = store.recentLists[i];
            return _RecentListCard(
              key: ValueKey(list.id),
              list: list,
              index: i,
              onView: () => _showViewModal(context, store, list.id),
            );
          }, childCount: store.recentLists.length),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 80)),
      ],
    );
  }

  Future<void> _showImportSheet(
    BuildContext context,
    GroceryStore store,
    String listId,
  ) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ImportSheet(
        onImport: (items, budget) {
          store.importToList(listId, items, budget: budget);
        },
      ),
    );
  }

  Future<void> _showEditItemsSheet(
    BuildContext context,
    GroceryStore store,
    String listId,
  ) async {
    final list = store.lists.where((l) => l.id == listId).firstOrNull;
    if (list == null) return;
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ChangeNotifierProvider.value(
        value: store,
        child: _EditItemsSheet(listId: listId),
      ),
    );
  }

  void _showViewModal(
    BuildContext context,
    GroceryStore store,
    String recentListId,
  ) {
    final list = store.recentLists
        .where((l) => l.id == recentListId)
        .firstOrNull;
    if (list == null) return;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ViewRecentModal(
        list: list,
        store: store,
        onReGrocery: () {
          store.reGroceryList(recentListId);
          Navigator.pop(context);
          widget.onGoShopping(recentListId)();
        },
      ),
    );
  }
}

// ──────────────────────────── Sub-widgets ──────────────────────────────

class _ListCard extends StatelessWidget {
  final dynamic list;
  final int index;
  final bool isEditing;
  final TextEditingController editCtrl;
  final VoidCallback onStartEdit;
  final VoidCallback onSaveEdit;
  final VoidCallback onDelete;
  final VoidCallback onGoShopping;
  final VoidCallback onImport;
  final VoidCallback onEdit;

  const _ListCard({
    super.key,
    required this.list,
    required this.index,
    required this.isEditing,
    required this.editCtrl,
    required this.onStartEdit,
    required this.onSaveEdit,
    required this.onDelete,
    required this.onGoShopping,
    required this.onImport,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    context.isDark;
    final total = list.items.fold(
      0.0,
      (double s, dynamic i) => s + (i.price as double) * (i.quantity as double),
    );

    return AppCard(
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: isEditing
                        ? Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: editCtrl,
                                  autofocus: true,
                                  style: GoogleFonts.plusJakartaSans(
                                    color: context.fg,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  decoration: InputDecoration(
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 6,
                                    ),
                                    isDense: true,
                                    fillColor: context.muted,
                                  ),
                                  onSubmitted: (_) => onSaveEdit(),
                                ),
                              ),
                              const SizedBox(width: 8),
                              IconBtn(
                                icon: Icons.check,
                                onTap: onSaveEdit,
                                color: context.primary,
                                bgColor: context.primary.withValues(alpha: 0.1),
                                size: 28,
                              ),
                            ],
                          )
                        : Row(
                            children: [
                              Flexible(
                                child: Text(
                                  list.name as String,
                                  style: GoogleFonts.plusJakartaSans(
                                    color: context.fg,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              GestureDetector(
                                onTap: onStartEdit,
                                child: Icon(
                                  Icons.edit_rounded,
                                  size: 14,
                                  color: context.mutedFg,
                                ),
                              ),
                            ],
                          ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: onDelete,
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        Icons.delete_outline_rounded,
                        size: 16,
                        color: context.mutedFg,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                '${(list.items as List).length} items · ${context.isDark ? '₱' : '\$'}${total.toStringAsFixed(2)}',
                style: GoogleFonts.plusJakartaSans(
                  color: context.mutedFg,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: GradientButton(
                      onTap: onGoShopping,
                      height: 40,
                      child: const GradientButtonText(
                        'Go Shopping Now',
                        icon: Icons.shopping_cart_rounded,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  _SmallBtn(
                    icon: Icons.auto_awesome,
                    label: 'Import',
                    color: context.accent,
                    bgColor: context.accent.withValues(alpha: 0.1),
                    onTap: onImport,
                  ),
                  const SizedBox(width: 8),
                  _SmallBtn(
                    icon: Icons.edit_rounded,
                    label: 'Edit',
                    color: context.fg,
                    bgColor: context.muted.withValues(alpha: 0.6),
                    onTap: onEdit,
                  ),
                ],
              ),
            ],
          ),
        )
        .animate(delay: Duration(milliseconds: index * 60))
        .fadeIn(duration: 300.ms)
        .slideY(begin: 0.2, end: 0);
  }
}

class _SmallBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final Color bgColor;
  final VoidCallback onTap;

  const _SmallBtn({
    required this.icon,
    required this.label,
    required this.color,
    required this.bgColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 4),
            Text(
              label,
              style: GoogleFonts.plusJakartaSans(
                color: color,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecentListCard extends StatelessWidget {
  final dynamic list;
  final int index;
  final VoidCallback onView;

  const _RecentListCard({
    super.key,
    required this.list,
    required this.index,
    required this.onView,
  });

  @override
  Widget build(BuildContext context) {
    final total = (list.items as List).fold(
      0.0,
      (double s, dynamic i) => s + (i.price as double) * (i.quantity as double),
    );

    return AppCard(
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      list.name as String,
                      style: GoogleFonts.plusJakartaSans(
                        color: context.fg,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(
                          Icons.calendar_today_outlined,
                          size: 11,
                          color: context.mutedFg,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _formatDate(list.date as DateTime),
                          style: GoogleFonts.plusJakartaSans(
                            color: context.mutedFg,
                            fontSize: 11,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          '\$${total.toStringAsFixed(2)}',
                          style: GoogleFonts.plusJakartaSans(
                            color: context.primary,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: onView,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: context.muted.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.visibility_outlined,
                        size: 13,
                        color: context.fg,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'View',
                        style: GoogleFonts.plusJakartaSans(
                          color: context.fg,
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        )
        .animate(delay: Duration(milliseconds: index * 60))
        .fadeIn(duration: 300.ms)
        .slideY(begin: 0.2, end: 0);
  }

  String _formatDate(DateTime d) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[d.month - 1]} ${d.day}, ${d.year}';
  }
}

class _ViewRecentModal extends StatelessWidget {
  final dynamic list;
  final GroceryStore store;
  final VoidCallback onReGrocery;

  const _ViewRecentModal({
    required this.list,
    required this.store,
    required this.onReGrocery,
  });

  @override
  Widget build(BuildContext context) {
    // ignore: unused_local_variable
    final items = list.items as List;
    final total = items.fold(
      0.0,
      (double s, dynamic i) => s + (i.price as double) * (i.quantity as double),
    );

    return Container(
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.8,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        list.name as String,
                        style: GoogleFonts.plusJakartaSans(
                          color: context.fg,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '\$${total.toStringAsFixed(2)}',
                        style: GoogleFonts.plusJakartaSans(
                          color: context.primary,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: context.muted,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.close, size: 16, color: context.mutedFg),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Flexible(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: items.length,
              itemBuilder: (_, i) {
                final item = items[i];
                return Container(
                  margin: const EdgeInsets.symmetric(vertical: 3),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: context.muted.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.name as String,
                              style: GoogleFonts.plusJakartaSans(
                                color: context.fg,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Text(
                              '${item.quantity % 1 == 0 ? (item.quantity as double).toInt() : item.quantity} ${item.unit}',
                              style: GoogleFonts.plusJakartaSans(
                                color: context.mutedFg,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '\$${((item.price as double) * (item.quantity as double)).toStringAsFixed(2)}',
                        style: GoogleFonts.plusJakartaSans(
                          color: context.fg,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: GradientButton(
              onTap: onReGrocery,
              height: 52,
              child: const GradientButtonText(
                'Re-grocery These Items',
                icon: Icons.shopping_cart_rounded,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ImportSheet extends StatefulWidget {
  final Function(List<GroceryItem>, double?) onImport;
  const _ImportSheet({required this.onImport});

  @override
  State<_ImportSheet> createState() => _ImportSheetState();
}

class _ImportSheetState extends State<_ImportSheet> {
  final _ctrl = TextEditingController();
  List<Map<String, dynamic>>? _parsed;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _parse() {
    final text = _ctrl.text;
    if (text.trim().isEmpty) return;
    // Simple parser similar to the React lib/parser
    final items = <Map<String, dynamic>>[];
    // double? _budget;

    final budgetMatch = RegExp(
      r'budget[:\s]+\$?(\d+(?:\.\d+)?)',
      caseSensitive: false,
    ).firstMatch(text);
    if (budgetMatch != null) {
      // _budget = double.tryParse(budgetMatch.group(1)!);
    }

    final lines = text.split(RegExp(r'[,\n]'));
    for (final line in lines) {
      final clean = line.trim();
      if (clean.isEmpty) continue;
      final qtyMatch = RegExp(
        r'(\d+(?:\.\d+)?)\s*(kg|g|L|ml|pcs|dozen|pack|bottle|bag|can|box)?',
        caseSensitive: false,
      ).firstMatch(clean);
      if (qtyMatch != null) {
        final qty = double.tryParse(qtyMatch.group(1)!) ?? 1;
        final unit = qtyMatch.group(2)?.toLowerCase() ?? 'pcs';
        final name = clean
            .replaceAll(qtyMatch.group(0)!, '')
            .replaceAll(RegExp(r'^\W+|\W+$'), '')
            .trim();
        if (name.isNotEmpty && !name.toLowerCase().contains('budget')) {
          items.add({'name': name, 'quantity': qty, 'unit': unit});
        }
      }
    }
    setState(() => _parsed = items.isEmpty ? null : items);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: context.muted,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      gradient: gradientAccent(context.isDark),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.auto_awesome,
                      size: 16,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Smart Import',
                    style: GoogleFonts.plusJakartaSans(
                      color: context.fg,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: context.muted,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.close,
                        size: 16,
                        color: context.mutedFg,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (_parsed == null) ...[
                Text(
                  'Paste a message — we\'ll extract items automatically.',
                  style: GoogleFonts.plusJakartaSans(
                    color: context.mutedFg,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _ctrl,
                  maxLines: 5,
                  autofocus: true,
                  style: GoogleFonts.plusJakartaSans(
                    color: context.fg,
                    fontSize: 14,
                  ),
                  decoration: InputDecoration(
                    hintText:
                        'e.g. "2kg tomatoes, 1 dozen eggs, 3 bottles of milk. Budget \$50"',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: GradientButton(
                    onTap: _parse,
                    isAccent: true,
                    height: 50,
                    child: const GradientButtonText(
                      'Parse Message',
                      icon: Icons.auto_awesome,
                    ),
                  ),
                ),
              ] else ...[
                Text(
                  'Found ${_parsed!.length} items',
                  style: GoogleFonts.plusJakartaSans(
                    color: context.mutedFg,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 8),
                ..._parsed!.map(
                  (item) => Container(
                    margin: const EdgeInsets.symmetric(vertical: 3),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: context.muted,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          item['name'] as String,
                          style: GoogleFonts.plusJakartaSans(
                            color: context.fg,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          '${item['quantity']} ${item['unit']}',
                          style: GoogleFonts.plusJakartaSans(
                            color: context.mutedFg,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _parsed = null),
                        child: Container(
                          height: 48,
                          decoration: BoxDecoration(
                            color: context.muted,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: Text(
                              'Re-parse',
                              style: GoogleFonts.plusJakartaSans(
                                color: context.fg,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: GradientButton(
                        onTap: () {
                          final items = _parsed!
                              .map(
                                (e) => GroceryItem(
                                  id: const Uuid().v4(),
                                  name: e['name'] as String,
                                  quantity: (e['quantity'] as num).toDouble(),
                                  unit: e['unit'] as String,
                                  price: 0,
                                  bought: false,
                                ),
                              )
                              .toList();
                          widget.onImport(items, null);
                          Navigator.pop(context);
                        },
                        height: 48,
                        child: const GradientButtonText('Add All'),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _EditItemsSheet extends StatefulWidget {
  final String listId;
  const _EditItemsSheet({required this.listId});

  @override
  State<_EditItemsSheet> createState() => _EditItemsSheetState();
}

class _EditItemsSheetState extends State<_EditItemsSheet> {
  @override
  Widget build(BuildContext context) {
    final store = context.watch<GroceryStore>();
    final list = store.lists.where((l) => l.id == widget.listId).firstOrNull;
    if (list == null) return const SizedBox();

    return Container(
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Edit Items',
                  style: GoogleFonts.plusJakartaSans(
                    color: context.fg,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: context.muted,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.close, size: 16, color: context.mutedFg),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          if (list.items.isEmpty)
            Expanded(
              child: Center(
                child: Text(
                  'No items',
                  style: GoogleFonts.plusJakartaSans(color: context.mutedFg),
                ),
              ),
            )
          else
            Flexible(
              child: ReorderableListView.builder(
                padding: const EdgeInsets.symmetric(
                  vertical: 8,
                  horizontal: 16,
                ),
                itemCount: list.items.length,
                onReorder: (oldIdx, newIdx) {
                  if (newIdx > oldIdx) newIdx--;
                  final items = [...list.items];
                  final item = items.removeAt(oldIdx);
                  items.insert(newIdx, item);
                  store.updateListItems(widget.listId, items);
                },
                itemBuilder: (_, i) {
                  final item = list.items[i];
                  return ListTile(
                    key: ValueKey(item.id),
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      item.name,
                      style: GoogleFonts.plusJakartaSans(
                        color: context.fg,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    subtitle: Text(
                      '${item.quantity % 1 == 0 ? item.quantity.toInt() : item.quantity} ${item.unit} · \$${(item.price * item.quantity).toStringAsFixed(2)}',
                      style: GoogleFonts.plusJakartaSans(
                        color: context.mutedFg,
                        fontSize: 12,
                      ),
                    ),
                    trailing: GestureDetector(
                      onTap: () {
                        final updated = list.items
                            .where((x) => x.id != item.id)
                            .toList();
                        store.updateListItems(widget.listId, updated);
                      },
                      child: Icon(
                        Icons.delete_outline,
                        color: context.mutedFg,
                        size: 20,
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
