import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/grocery_item.dart';
import '../providers/grocery_store.dart';
import '../theme/app_theme.dart';
import '../widgets/shared.dart';

class GroceryItemCard extends StatefulWidget {
  final GroceryItem item;
  final int index;

  const GroceryItemCard({super.key, required this.item, required this.index});

  @override
  State<GroceryItemCard> createState() => _GroceryItemCardState();
}

class _GroceryItemCardState extends State<GroceryItemCard> {
  bool _editingPrice = false;
  late TextEditingController _priceCtrl;

  @override
  void initState() {
    super.initState();
    _priceCtrl = TextEditingController(text: widget.item.price.toString());
  }

  @override
  void dispose() {
    _priceCtrl.dispose();
    super.dispose();
  }

  void _savePrice(GroceryStore store) {
    final val = double.tryParse(_priceCtrl.text);
    if (val != null && val >= 0) {
      store.updateItem(widget.item.id, widget.item.copyWith(price: val));
    }
    setState(() => _editingPrice = false);
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<GroceryStore>();
    final item = widget.item;

    return AppCard(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Opacity(
            opacity: item.bought ? 0.6 : 1.0,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  // Checkbox
                  GestureDetector(
                    onTap: () => store.toggleBought(item.id),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: item.bought
                              ? context.primary
                              : context.mutedFg.withValues(alpha: 0.4),
                          width: 2,
                        ),
                        color: item.bought
                            ? context.primary
                            : Colors.transparent,
                      ),
                      child: item.bought
                          ? const Icon(
                              Icons.check,
                              size: 14,
                              color: Colors.white,
                            ).animate().scale(
                              begin: const Offset(0, 0),
                              end: const Offset(1, 1),
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Name & details
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.name,
                          style: GoogleFonts.plusJakartaSans(
                            color: item.bought ? context.mutedFg : context.fg,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            decoration: item.bought
                                ? TextDecoration.lineThrough
                                : TextDecoration.none,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Text(
                              '${item.quantity % 1 == 0 ? item.quantity.toInt() : item.quantity} ${item.unit}',
                              style: GoogleFonts.plusJakartaSans(
                                color: context.mutedFg,
                                fontSize: 12,
                              ),
                            ),
                            Text(
                              ' · ',
                              style: TextStyle(
                                color: context.mutedFg,
                                fontSize: 12,
                              ),
                            ),
                            _editingPrice
                                ? SizedBox(
                                    width: 60,
                                    height: 22,
                                    child: TextField(
                                      controller: _priceCtrl,
                                      keyboardType:
                                          const TextInputType.numberWithOptions(
                                            decimal: true,
                                          ),
                                      autofocus: true,
                                      style: GoogleFonts.plusJakartaSans(
                                        color: context.fg,
                                        fontSize: 12,
                                      ),
                                      decoration: InputDecoration(
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                              horizontal: 6,
                                            ),
                                        isDense: true,
                                        fillColor: context.muted,
                                      ),
                                      onSubmitted: (_) => _savePrice(store),
                                      onTapOutside: (_) => _savePrice(store),
                                    ),
                                  )
                                : GestureDetector(
                                    onTap: () {
                                      _priceCtrl.text = item.price
                                          .toStringAsFixed(2);
                                      setState(() => _editingPrice = true);
                                    },
                                    child: Text(
                                      '${store.currencySymbol}${(item.price * item.quantity).toStringAsFixed(2)}',
                                      style: GoogleFonts.plusJakartaSans(
                                        color: context.mutedFg,
                                        fontSize: 12,
                                        decoration: TextDecoration.underline,
                                        decorationStyle:
                                            TextDecorationStyle.dotted,
                                      ),
                                    ),
                                  ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // Quantity stepper
                  Row(
                    children: [
                      _stepBtn(context, Icons.remove, () {
                        if (item.quantity > 1) {
                          store.updateItem(
                            item.id,
                            item.copyWith(quantity: item.quantity - 1),
                          );
                        }
                      }),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Text(
                          '${item.quantity % 1 == 0 ? item.quantity.toInt() : item.quantity}',
                          style: GoogleFonts.plusJakartaSans(
                            color: context.fg,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      _stepBtn(
                        context,
                        Icons.add,
                        () => store.updateItem(
                          item.id,
                          item.copyWith(quantity: item.quantity + 1),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 8),
                  // Delete
                  GestureDetector(
                    onTap: () => store.removeItem(item.id),
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        Icons.delete_outline_rounded,
                        size: 18,
                        color: context.mutedFg,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        )
        .animate(delay: Duration(milliseconds: widget.index * 40))
        .fadeIn(duration: 300.ms)
        .slideY(begin: 0.3, end: 0);
  }

  Widget _stepBtn(BuildContext context, IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: context.muted,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 14, color: context.mutedFg),
      ),
    );
  }
}
