import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/grocery_store.dart';
import '../theme/app_theme.dart';
import '../widgets/shared.dart';
import '../widgets/budget_card.dart';
import '../widgets/grocery_item_card.dart';
import '../widgets/add_item_sheet.dart';

class ShoppingScreen extends StatefulWidget {
  final VoidCallback onGoToLists;
  const ShoppingScreen({super.key, required this.onGoToLists});

  @override
  State<ShoppingScreen> createState() => _ShoppingScreenState();
}

class _ShoppingScreenState extends State<ShoppingScreen> {
  bool _editingName = false;
  late TextEditingController _nameCtrl;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  void _saveName(GroceryStore store) {
    final n = _nameCtrl.text.trim();
    if (n.isNotEmpty && store.activeListId != null) {
      store.renameList(store.activeListId!, n);
    }
    setState(() => _editingName = false);
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<GroceryStore>();
    final dark = context.isDark;

    if (store.activeList == null) {
      return _emptyState(context);
    }

    final list = store.activeList!;
    final unbought = list.items.where((i) => !i.bought).toList();
    final bought = list.items.where((i) => i.bought).toList();

    return Stack(
      children: [
        CustomScrollView(
          slivers: [
            // Header
            SliverToBoxAdapter(
              child:
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'SHOPPING',
                          style: GoogleFonts.plusJakartaSans(
                            color: context.mutedFg,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1.5,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Expanded(
                              child: _editingName
                                  ? Row(
                                      children: [
                                        Expanded(
                                          child: TextField(
                                            controller: _nameCtrl,
                                            autofocus: true,
                                            style: GoogleFonts.plusJakartaSans(
                                              color: context.fg,
                                              fontSize: 22,
                                              fontWeight: FontWeight.w800,
                                            ),
                                            decoration: InputDecoration(
                                              contentPadding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 12,
                                                    vertical: 8,
                                                  ),
                                              isDense: true,
                                              fillColor: context.muted,
                                            ),
                                            onSubmitted: (_) =>
                                                _saveName(store),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        IconBtn(
                                          icon: Icons.check_circle_outline,
                                          onTap: () => _saveName(store),
                                          color: context.primary,
                                          bgColor: context.primary.withValues(
                                            alpha: 0.1,
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        IconBtn(
                                          icon: Icons.close,
                                          onTap: () => setState(
                                            () => _editingName = false,
                                          ),
                                        ),
                                      ],
                                    )
                                  : Row(
                                      children: [
                                        Flexible(
                                          child: Text(
                                            list.name,
                                            style: GoogleFonts.plusJakartaSans(
                                              color: context.fg,
                                              fontSize: 24,
                                              fontWeight: FontWeight.w800,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        GestureDetector(
                                          onTap: () {
                                            _nameCtrl.text = list.name;
                                            setState(() => _editingName = true);
                                          },
                                          child: Icon(
                                            Icons.edit_rounded,
                                            size: 16,
                                            color: context.mutedFg,
                                          ),
                                        ),
                                      ],
                                    ),
                            ),
                            GestureDetector(
                              onTap: () {
                                showDialog(
                                  context: context,
                                  builder: (_) => _FinishDialog(store: store),
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: context.primary.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.check_circle_outline,
                                      size: 14,
                                      color: context.primary,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      'Finish',
                                      style: GoogleFonts.plusJakartaSans(
                                        color: context.primary,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ).animate().fadeIn().slideY(
                    begin: -0.2,
                    end: 0,
                    duration: 300.ms,
                  ),
            ),

            // Budget card
            SliverToBoxAdapter(child: const BudgetCard()),

            const SliverToBoxAdapter(child: SizedBox(height: 20)),

            // Items
            if (list.items.isEmpty)
              SliverToBoxAdapter(child: _emptyItems(context)),

            if (unbought.isNotEmpty) ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 8,
                  ),
                  child: SectionLabel('To Buy (${unbought.length})'),
                ),
              ),
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (ctx, i) => GroceryItemCard(item: unbought[i], index: i),
                  childCount: unbought.length,
                ),
              ),
            ],

            if (bought.isNotEmpty) ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                  child: SectionLabel('Done (${bought.length})'),
                ),
              ),
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (ctx, i) => GroceryItemCard(item: bought[i], index: i),
                  childCount: bought.length,
                ),
              ),
            ],

            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),

        // FAB
        Positioned(
          bottom: 24,
          right: 24,
          child:
              GestureDetector(
                onTap: () => showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (_) => ChangeNotifierProvider.value(
                    value: store,
                    child: const AddItemSheet(),
                  ),
                ),
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    gradient: gradientPrimary(dark),
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: context.primary.withValues(alpha: 0.35),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: const Icon(Icons.add, color: Colors.white, size: 26),
                ),
              ).animate().scale(
                begin: const Offset(0, 0),
                end: const Offset(1, 1),
                duration: 400.ms,
                curve: Curves.elasticOut,
              ),
        ),
      ],
    );
  }

  Widget _emptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: context.muted,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(
                Icons.shopping_cart_outlined,
                size: 36,
                color: context.mutedFg,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'No active list',
              style: GoogleFonts.plusJakartaSans(
                color: context.fg,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Go to Lists to create or select a list, then tap "Go Shopping Now".',
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                color: context.mutedFg,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 24),
            GradientButton(
              onTap: widget.onGoToLists,
              height: 48,
              child: const GradientButtonText('Go to Lists'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _emptyItems(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 60),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: context.muted,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              Icons.shopping_cart_outlined,
              size: 28,
              color: context.mutedFg,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Your list is empty',
            style: GoogleFonts.plusJakartaSans(
              color: context.mutedFg,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Tap + to add items',
            style: GoogleFonts.plusJakartaSans(
              color: context.mutedFg,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _FinishDialog extends StatelessWidget {
  final GroceryStore store;
  const _FinishDialog({required this.store});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: context.cardColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(
        'Finish Shopping?',
        style: GoogleFonts.plusJakartaSans(
          color: context.fg,
          fontWeight: FontWeight.w700,
        ),
      ),
      content: Text(
        'This will move the list to Recent Lists.',
        style: GoogleFonts.plusJakartaSans(
          color: context.mutedFg,
          fontSize: 14,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(
            'Cancel',
            style: GoogleFonts.plusJakartaSans(color: context.mutedFg),
          ),
        ),
        TextButton(
          onPressed: () {
            store.finishShopping();
            Navigator.pop(context);
          },
          child: Text(
            'Finish',
            style: GoogleFonts.plusJakartaSans(
              color: context.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
