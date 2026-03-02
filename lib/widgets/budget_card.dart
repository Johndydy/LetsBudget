import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/grocery_store.dart';
import '../theme/app_theme.dart';
import '../widgets/shared.dart';

class BudgetCard extends StatefulWidget {
  const BudgetCard({super.key});

  @override
  State<BudgetCard> createState() => _BudgetCardState();
}

class _BudgetCardState extends State<BudgetCard> {
  bool _editing = false;
  late TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _save(GroceryStore store) {
    final val = double.tryParse(_ctrl.text);
    if (val != null && val > 0) store.setBudget(val);
    setState(() => _editing = false);
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<GroceryStore>();
    final dark = context.isDark;
    final budget = store.activeList?.budget ?? 0;
    final spent = store.boughtTotal;
    final remaining = budget - spent;
    final pct = budget > 0 ? (spent / budget).clamp(0.0, 1.0) : 0.0;
    final isOver = spent > budget;

    return AppCard(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  gradient: gradientPrimary(dark),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.account_balance_wallet_rounded,
                  size: 16,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Budget Overview',
                style: GoogleFonts.plusJakartaSans(
                  color: context.fg,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              // Budget column
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'BUDGET',
                      style: GoogleFonts.plusJakartaSans(
                        color: context.mutedFg,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 4),
                    _editing
                        ? Row(
                            children: [
                              SizedBox(
                                width: 80,
                                child: TextField(
                                  controller: _ctrl,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                  autofocus: true,
                                  style: GoogleFonts.plusJakartaSans(
                                    color: context.fg,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                  ),
                                  decoration: InputDecoration(
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    isDense: true,
                                    fillColor: context.muted,
                                  ),
                                  onSubmitted: (_) => _save(store),
                                ),
                              ),
                              const SizedBox(width: 6),
                              GestureDetector(
                                onTap: () => _save(store),
                                child: Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    color: context.primary.withValues(
                                      alpha: 0.12,
                                    ),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Icon(
                                    Icons.check,
                                    size: 14,
                                    color: context.primary,
                                  ),
                                ),
                              ),
                            ],
                          )
                        : GestureDetector(
                            onTap: () {
                              _ctrl.text = budget.toStringAsFixed(2);
                              setState(() => _editing = true);
                            },
                            child: Row(
                              children: [
                                Text(
                                  store.formatAmount(budget),
                                  style: GoogleFonts.plusJakartaSans(
                                    color: context.fg,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Icon(
                                  Icons.edit_rounded,
                                  size: 12,
                                  color: context.mutedFg,
                                ),
                              ],
                            ),
                          ),
                  ],
                ),
              ),
              // Total column
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'TOTAL',
                      style: GoogleFonts.plusJakartaSans(
                        color: context.mutedFg,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      store.formatAmount(spent),
                      style: GoogleFonts.plusJakartaSans(
                        color: context.primary,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              // Left column
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'LEFT',
                      style: GoogleFonts.plusJakartaSans(
                        color: context.mutedFg,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      store.formatAmount(remaining.abs()),
                      style: GoogleFonts.plusJakartaSans(
                        color: isOver ? context.destructive : context.fg,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: Stack(
              children: [
                Container(height: 10, color: context.muted),
                AnimatedFractionallySizedBox(
                  duration: const Duration(milliseconds: 800),
                  curve: Curves.easeOut,
                  widthFactor: pct,
                  child: Container(
                    height: 10,
                    decoration: BoxDecoration(
                      gradient: isOver
                          ? LinearGradient(
                              colors: [
                                context.destructive,
                                context.destructive,
                              ],
                            )
                          : gradientPrimary(dark),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (isOver) ...[
            const SizedBox(height: 8),
            Text(
              '⚠ Over budget by ${store.formatAmount(spent - budget)}',
              style: GoogleFonts.plusJakartaSans(
                color: context.destructive,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ).animate().fadeIn(),
          ],
        ],
      ),
    ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.2, end: 0);
  }
}
