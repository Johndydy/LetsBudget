import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../models/grocery_item.dart';
import '../models/suggestions.dart';
import '../providers/grocery_store.dart';
import '../theme/app_theme.dart';
import '../widgets/shared.dart';

const _uuid = Uuid();

class AddItemSheet extends StatefulWidget {
  const AddItemSheet({super.key});

  @override
  State<AddItemSheet> createState() => _AddItemSheetState();
}

class _AddItemSheetState extends State<AddItemSheet> {
  final _nameCtrl = TextEditingController();
  final _qtyCtrl = TextEditingController(text: '1');
  final _priceCtrl = TextEditingController();
  String _unit = 'pcs';
  String _selectedCategory = 'All';
  bool _showSuggestions = true;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _qtyCtrl.dispose();
    _priceCtrl.dispose();
    super.dispose();
  }

  void _pickSuggestion(SuggestionItem s) {
    _nameCtrl.text = s.name;
    _qtyCtrl.text = '1';
    _priceCtrl.text = s.price.toString();
    setState(() {
      _unit = s.unit;
      _showSuggestions = false;
    });
  }

  void _submit(BuildContext context, GroceryStore store) {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) return;
    final qty = double.tryParse(_qtyCtrl.text) ?? 1;
    final price = double.tryParse(_priceCtrl.text) ?? 0;

    final existing = store.allSuggestions
        .where((s) => s.name.toLowerCase() == name.toLowerCase())
        .firstOrNull;
    if (existing == null) {
      store.saveCustomItem(
        SuggestionItem(
          name: name,
          category: 'Other',
          unit: _unit,
          price: price,
        ),
      );
    }

    store.addItem(
      GroceryItem(
        id: _uuid.v4(),
        name: name,
        quantity: qty,
        unit: _unit,
        price: price,
        bought: false,
        category: existing?.category,
      ),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<GroceryStore>();
    final allSuggestions = store.allSuggestions;
    final filtered = allSuggestions.where((s) {
      final catMatch =
          _selectedCategory == 'All' || s.category == _selectedCategory;
      final q = _nameCtrl.text.toLowerCase();
      final nameMatch = q.isEmpty || s.name.toLowerCase().contains(q);
      return catMatch && nameMatch;
    }).toList();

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
              // Handle + header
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
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Add Item',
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
                      child: Icon(
                        Icons.close,
                        size: 16,
                        color: context.mutedFg,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              // Search
              TextField(
                controller: _nameCtrl,
                autofocus: true,
                onChanged: (_) => setState(() => _showSuggestions = true),
                onTap: () => setState(() => _showSuggestions = true),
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
              const SizedBox(height: 12),
              // Category tabs
              if (_showSuggestions) ...[
                SingleChildScrollView(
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
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: sel ? context.primary : context.muted,
                            borderRadius: BorderRadius.circular(8),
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
                const SizedBox(height: 12),
                // Suggestions
                if (filtered.isNotEmpty) ...[
                  SectionLabel('Suggestions'),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: filtered.take(20).map((s) {
                      return GestureDetector(
                        onTap: () => _pickSuggestion(s),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: context.cardColor,
                            border: Border.all(color: context.borderColor),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.add, size: 12, color: context.fg),
                              const SizedBox(width: 4),
                              Text(
                                s.name,
                                style: GoogleFonts.plusJakartaSans(
                                  color: context.fg,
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
                  const SizedBox(height: 16),
                ],
              ],
              // Manual inputs
              Row(
                children: [
                  Expanded(
                    child: _inputField(
                      context,
                      label: 'QTY',
                      controller: _qtyCtrl,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: _unitDropdown(context)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _inputField(
                      context,
                      label: 'PRICE',
                      controller: _priceCtrl,
                      hint: '0.00',
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: GradientButton(
                  onTap: () => _submit(context, store),
                  height: 52,
                  child: const GradientButtonText(
                    'Add to List',
                    icon: Icons.add,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _inputField(
    BuildContext context, {
    required String label,
    required TextEditingController controller,
    String? hint,
    TextInputType? keyboardType,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            color: context.mutedFg,
            fontSize: 10,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          style: GoogleFonts.plusJakartaSans(
            color: context.fg,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
          decoration: InputDecoration(hintText: hint),
        ),
      ],
    );
  }

  Widget _unitDropdown(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'UNIT',
          style: GoogleFonts.plusJakartaSans(
            color: context.mutedFg,
            fontSize: 10,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          initialValue: _unit,
          onChanged: (v) => setState(() => _unit = v!),
          decoration: InputDecoration(
            fillColor: context.muted,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 14,
            ),
          ),
          dropdownColor: context.cardColor,
          style: GoogleFonts.plusJakartaSans(
            color: context.fg,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
          items: kUnits
              .map((u) => DropdownMenuItem(value: u, child: Text(u)))
              .toList(),
        ),
      ],
    );
  }
}
