import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../models/suggestions.dart';
import '../providers/grocery_store.dart';
import '../theme/app_theme.dart';
import '../widgets/shared.dart';

class QuickAddScreen extends StatefulWidget {
  final String listName;
  final VoidCallback onBack;
  final Function(List<SuggestionItem>) onDone;
  final Function(List<SuggestionItem>) onGoShopping;

  const QuickAddScreen({
    super.key,
    required this.listName,
    required this.onBack,
    required this.onDone,
    required this.onGoShopping,
  });

  @override
  State<QuickAddScreen> createState() => _QuickAddScreenState();
}

class _QuickAddScreenState extends State<QuickAddScreen> {
  String _selectedCategory = 'All';
  final List<SuggestionItem> _addedItems = [];
  final _searchCtrl = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  bool _isAdded(String name) =>
      _addedItems.any((i) => i.name.toLowerCase() == name.toLowerCase());

  void _toggleItem(SuggestionItem s) {
    setState(() {
      if (_isAdded(s.name)) {
        _addedItems.removeWhere(
          (i) => i.name.toLowerCase() == s.name.toLowerCase(),
        );
      } else {
        _addedItems.add(s);
      }
    });
  }

  void _addCustom(String name) {
    if (name.isEmpty || _isAdded(name)) return;
    final item = SuggestionItem(
      name: name,
      category: 'Other',
      unit: 'pcs',
      price: 0,
    );
    setState(() {
      _addedItems.add(item);
      _searchCtrl.clear();
      _searchQuery = '';
    });
    context.read<GroceryStore>().saveCustomItem(item);
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<GroceryStore>();
    final dark = context.isDark;
    final suggestions = store.allSuggestions.where((s) {
      final catMatch =
          _selectedCategory == 'All' || s.category == _selectedCategory;
      final nameMatch =
          _searchQuery.isEmpty ||
          s.name.toLowerCase().contains(_searchQuery.toLowerCase());
      return catMatch && nameMatch;
    }).toList();

    return Scaffold(
      backgroundColor: context.bg,
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              // Header
              SliverToBoxAdapter(
                child:
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 56, 20, 12),
                      child: Row(
                        children: [
                          GestureDetector(
                            onTap: widget.onBack,
                            child: Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: context.muted,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                Icons.arrow_back_rounded,
                                color: context.fg,
                                size: 18,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'NEW LIST',
                                style: GoogleFonts.plusJakartaSans(
                                  color: context.mutedFg,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 1.5,
                                ),
                              ),
                              Text(
                                widget.listName,
                                style: GoogleFonts.plusJakartaSans(
                                  color: context.fg,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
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

              // Search
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _searchCtrl,
                          onChanged: (v) => setState(() => _searchQuery = v),
                          style: GoogleFonts.plusJakartaSans(
                            color: context.fg,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Search or type a new item...',
                            prefixIcon: Icon(
                              Icons.search,
                              color: context.mutedFg,
                              size: 18,
                            ),
                          ),
                        ),
                      ),
                      if (_searchCtrl.text.trim().isNotEmpty &&
                          !store.allSuggestions.any(
                            (s) =>
                                s.name.toLowerCase() ==
                                _searchCtrl.text.trim().toLowerCase(),
                          )) ...[
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () => _addCustom(_searchCtrl.text.trim()),
                          child: Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              gradient: gradientPrimary(dark),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.add,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              // Category tabs
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: kCategories.map((cat) {
                        final sel = _selectedCategory == cat;
                        return GestureDetector(
                          onTap: () => setState(() => _selectedCategory = cat),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            margin: const EdgeInsets.only(right: 8),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: sel ? context.primary : context.muted,
                              borderRadius: BorderRadius.circular(10),
                              boxShadow: sel
                                  ? [
                                      BoxShadow(
                                        color: context.primary.withValues(
                                          alpha: 0.25,
                                        ),
                                        blurRadius: 8,
                                        offset: const Offset(0, 2),
                                      ),
                                    ]
                                  : null,
                            ),
                            child: Text(
                              cat,
                              style: GoogleFonts.plusJakartaSans(
                                color: sel ? Colors.white : context.mutedFg,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ),

              // Chips grid
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SectionLabel('Quick Add'),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: suggestions.map((s) {
                          final added = _isAdded(s.name);
                          return GestureDetector(
                            onTap: () => _toggleItem(s),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 9,
                              ),
                              decoration: BoxDecoration(
                                color: added
                                    ? context.primary.withValues(alpha: 0.1)
                                    : context.cardColor,
                                border: Border.all(
                                  color: added
                                      ? context.primary
                                      : context.borderColor,
                                  width: 2,
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  AnimatedRotation(
                                    turns: added ? 0.125 : 0,
                                    duration: const Duration(milliseconds: 200),
                                    child: Icon(
                                      Icons.add,
                                      size: 14,
                                      color: added
                                          ? context.primary
                                          : context.fg,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    s.name,
                                    style: GoogleFonts.plusJakartaSans(
                                      color: added
                                          ? context.primary
                                          : context.fg,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ),

              // Added items preview
              if (_addedItems.isNotEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 120),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SectionLabel('Your List (${_addedItems.length} items)'),
                        const SizedBox(height: 10),
                        ..._addedItems.map(
                          (item) => Container(
                            margin: const EdgeInsets.symmetric(vertical: 3),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: context.cardColor,
                              border: Border.all(
                                color: context.borderColor.withValues(
                                  alpha: 0.6,
                                ),
                              ),
                              borderRadius: BorderRadius.circular(14),
                              boxShadow: [
                                BoxShadow(
                                  color: context.fg.withValues(alpha: 0.03),
                                  blurRadius: 8,
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 28,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    color: context.primary.withValues(
                                      alpha: 0.1,
                                    ),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Center(
                                    child: Text(
                                      '1',
                                      style: GoogleFonts.plusJakartaSans(
                                        color: context.primary,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ).animate().scale(
                                  begin: const Offset(0, 0),
                                  end: const Offset(1, 1),
                                  duration: 300.ms,
                                  curve: Curves.elasticOut,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    item.name,
                                    style: GoogleFonts.plusJakartaSans(
                                      color: context.fg,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                Text(
                                  item.unit,
                                  style: GoogleFonts.plusJakartaSans(
                                    color: context.mutedFg,
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                GestureDetector(
                                  onTap: () =>
                                      setState(() => _addedItems.remove(item)),
                                  child: Icon(
                                    Icons.close,
                                    size: 16,
                                    color: context.mutedFg,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),

          // Bottom action bar
          if (_addedItems.isNotEmpty)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [context.bg.withValues(alpha: 0), context.bg],
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => widget.onDone(_addedItems),
                        child: Container(
                          height: 52,
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: context.primary,
                              width: 2,
                            ),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.edit_rounded,
                                size: 16,
                                color: context.primary,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Edit List',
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
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: GradientButton(
                        onTap: () => widget.onGoShopping(_addedItems),
                        height: 52,
                        child: const GradientButtonText(
                          'Go Shopping',
                          icon: Icons.shopping_cart_rounded,
                        ),
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.3, end: 0),
            ),
        ],
      ),
    );
  }
}
