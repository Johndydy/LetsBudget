import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/grocery_store.dart';
import '../theme/app_theme.dart';
import '../widgets/shared.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<GroceryStore>();
    final dark = context.isDark;

    final allItems = [...store.recentLists.expand((l) => l.items)];
    final totalSpent = allItems.fold(0.0, (s, i) => s + i.price * i.quantity);
    final totalTrips = store.recentLists.length;

    // Most purchased
    final freq = <String, double>{};
    for (final i in allItems) {
      freq[i.name] = (freq[i.name] ?? 0) + i.quantity;
    }
    final topItems = freq.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final top5 = topItems.take(5).toList();
    final maxFreq = top5.isNotEmpty ? top5.first.value : 1.0;

    // Monthly chart data (mock-ish like in React)
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun'];
    final avgSpend = totalTrips > 0 ? totalSpent / totalTrips : 0.0;
    final monthlyAmounts = store.recentLists.isNotEmpty
        ? List.generate(
            6,
            (i) => (avgSpend * (0.7 + (i * 0.13) % 0.6)).roundToDouble(),
          )
        : List.filled(6, 0.0);
    final maxMonth = monthlyAmounts.reduce((a, b) => a > b ? a : b);

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            children: [
              const ScreenHeader(label: 'Insights', title: 'Analytics'),

              // Total spent card
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: AppCard(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Column(
                        children: [
                          Text(
                            store.formatAmount(totalSpent),
                            style: GoogleFonts.plusJakartaSans(
                              color: context.fg,
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            'Total Spent',
                            style: GoogleFonts.plusJakartaSans(
                              color: context.mutedFg,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.2, end: 0),
              ),

              // Monthly chart
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child:
                    AppCard(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Monthly Spending',
                                style: GoogleFonts.plusJakartaSans(
                                  color: context.fg,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 16),
                              SizedBox(
                                height: 120,
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: List.generate(6, (i) {
                                    final pct = maxMonth > 0
                                        ? monthlyAmounts[i] / maxMonth
                                        : 0.0;
                                    return Expanded(
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 2,
                                        ),
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.end,
                                          children: [
                                            Flexible(
                                              child: FractionallySizedBox(
                                                heightFactor: pct.clamp(
                                                  0.05,
                                                  1.0,
                                                ),
                                                child:
                                                    Container(
                                                          decoration: BoxDecoration(
                                                            gradient:
                                                                gradientPrimary(
                                                                  dark,
                                                                ),
                                                            borderRadius:
                                                                BorderRadius.circular(
                                                                  6,
                                                                ),
                                                          ),
                                                        )
                                                        .animate(
                                                          delay: Duration(
                                                            milliseconds:
                                                                i * 80 + 300,
                                                          ),
                                                        )
                                                        .scaleY(
                                                          begin: 0,
                                                          end: 1,
                                                          curve: Curves.easeOut,
                                                          duration: 600.ms,
                                                          alignment: Alignment
                                                              .bottomCenter,
                                                        ),
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              months[i],
                                              style:
                                                  GoogleFonts.plusJakartaSans(
                                                    color: context.mutedFg,
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  }),
                                ),
                              ),
                            ],
                          ),
                        )
                        .animate()
                        .fadeIn(duration: 400.ms, delay: 100.ms)
                        .slideY(begin: 0.2, end: 0),
              ),

              // Most purchased
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                child:
                    AppCard(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Most Purchased',
                                style: GoogleFonts.plusJakartaSans(
                                  color: context.fg,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 16),
                              if (top5.isEmpty)
                                Text(
                                  'No data yet — start shopping!',
                                  style: GoogleFonts.plusJakartaSans(
                                    color: context.mutedFg,
                                    fontSize: 12,
                                  ),
                                ),
                              ...top5.asMap().entries.map((entry) {
                                final i = entry.key;
                                final name = entry.value.key;
                                final count = entry.value.value;
                                final pct = count / maxFreq;
                                return Column(
                                  children: [
                                    if (i > 0) const SizedBox(height: 12),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          name,
                                          style: GoogleFonts.plusJakartaSans(
                                            color: context.fg,
                                            fontSize: 13,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                        Text(
                                          '${count % 1 == 0 ? count.toInt() : count}x',
                                          style: GoogleFonts.plusJakartaSans(
                                            color: context.mutedFg,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Stack(
                                      children: [
                                        Container(
                                          height: 6,
                                          decoration: BoxDecoration(
                                            color: context.muted,
                                            borderRadius: BorderRadius.circular(
                                              4,
                                            ),
                                          ),
                                        ),
                                        FractionallySizedBox(
                                              widthFactor: pct,
                                              child: Container(
                                                height: 6,
                                                decoration: BoxDecoration(
                                                  gradient: gradientAccent(
                                                    dark,
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.circular(4),
                                                ),
                                              ),
                                            )
                                            .animate(
                                              delay: Duration(
                                                milliseconds: i * 80 + 500,
                                              ),
                                            )
                                            .custom(
                                              duration: 500.ms,
                                              begin: 0,
                                              end: 1,
                                              curve: Curves.easeOut,
                                              builder: (ctx, value, child) =>
                                                  FractionallySizedBox(
                                                    widthFactor: pct * value,
                                                    child: Container(
                                                      height: 6,
                                                      decoration: BoxDecoration(
                                                        gradient:
                                                            gradientAccent(
                                                              dark,
                                                            ),
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              4,
                                                            ),
                                                      ),
                                                    ),
                                                  ),
                                            ),
                                      ],
                                    ),
                                  ],
                                );
                              }),
                            ],
                          ),
                        )
                        .animate()
                        .fadeIn(duration: 400.ms, delay: 200.ms)
                        .slideY(begin: 0.2, end: 0),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
