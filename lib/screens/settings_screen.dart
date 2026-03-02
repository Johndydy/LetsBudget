import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/grocery_store.dart';
import '../theme/app_theme.dart';
import '../widgets/shared.dart';

const _allCurrencies = [
  {'code': 'USD', 'symbol': '\$'},
  {'code': 'EUR', 'symbol': '€'},
  {'code': 'GBP', 'symbol': '£'},
  {'code': 'PHP', 'symbol': '₱'},
  {'code': 'JPY', 'symbol': '¥'},
  {'code': 'INR', 'symbol': '₹'},
  {'code': 'AUD', 'symbol': 'A\$'},
  {'code': 'CAD', 'symbol': 'C\$'},
  {'code': 'KRW', 'symbol': '₩'},
  {'code': 'MYR', 'symbol': 'RM'},
];

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<GroceryStore>();

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const ScreenHeader(label: 'Preferences', title: 'Settings'),

              // Appearance section
              _Section(
                index: 0,
                title: 'Appearance',
                children: [
                  _SettingsRow(
                    icon: store.darkMode
                        ? Icons.dark_mode_rounded
                        : Icons.light_mode_rounded,
                    label: 'Dark Mode',
                    trailing: GestureDetector(
                      onTap: () => store.setDarkMode(!store.darkMode),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        width: 46,
                        height: 26,
                        decoration: BoxDecoration(
                          color: store.darkMode
                              ? context.primary
                              : context.muted,
                          borderRadius: BorderRadius.circular(13),
                        ),
                        padding: const EdgeInsets.all(2),
                        child: AnimatedAlign(
                          duration: const Duration(milliseconds: 250),
                          curve: Curves.easeInOut,
                          alignment: store.darkMode
                              ? Alignment.centerRight
                              : Alignment.centerLeft,
                          child: Container(
                            width: 22,
                            height: 22,
                            decoration: BoxDecoration(
                              color: context.cardColor,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.15),
                                  blurRadius: 4,
                                  offset: const Offset(0, 1),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              // Preferences section
              _Section(
                index: 1,
                title: 'Preferences',
                children: [
                  _SettingsRow(
                    icon: Icons.paid_rounded,
                    label: 'Currency',
                    trailing: DropdownButton<String>(
                      value: store.currency,
                      onChanged: (v) {
                        if (v != null) store.setCurrency(v);
                      },
                      underline: const SizedBox(),
                      dropdownColor: context.cardColor,
                      style: GoogleFonts.plusJakartaSans(
                        color: context.fg,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                      items: _allCurrencies
                          .map(
                            (c) => DropdownMenuItem(
                              value: c['code'],
                              child: Text(
                                '${c['symbol']} ${c['code']}',
                                style: GoogleFonts.plusJakartaSans(
                                  color: context.fg,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                ],
              ),

              // Data management section
              _Section(
                index: 2,
                title: 'Data Management',
                children: [
                  _SettingsRow(
                    icon: Icons.delete_outline_rounded,
                    label: 'Clear All Data',
                    trailing: GestureDetector(
                      onTap: () => _confirmClear(context, store),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: context.destructive.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'Clear',
                          style: GoogleFonts.plusJakartaSans(
                            color: context.destructive,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              // About section
              _Section(
                index: 3,
                title: 'About',
                children: [
                  _SettingsRow(
                    icon: Icons.info_outline_rounded,
                    label: 'Version',
                    trailing: Text(
                      '1.0.0',
                      style: GoogleFonts.plusJakartaSans(
                        color: context.mutedFg,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ],
    );
  }

  void _confirmClear(BuildContext context, GroceryStore store) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: context.cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: context.destructive.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.delete_outline_rounded,
                color: context.destructive,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Clear All Data?',
                style: GoogleFonts.plusJakartaSans(
                  color: context.fg,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        content: Text(
          'This will permanently delete all your grocery lists, items, and preferences. This action cannot be undone.',
          style: GoogleFonts.plusJakartaSans(
            color: context.mutedFg,
            fontSize: 13,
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
            onPressed: () async {
              await store.clearAllData();
              if (context.mounted) Navigator.pop(context);
            },
            child: Text(
              'Clear All',
              style: GoogleFonts.plusJakartaSans(
                color: context.destructive,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final int index;
  final String title;
  final List<Widget> children;

  const _Section({
    required this.index,
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionLabel(
                title,
                padding: const EdgeInsets.only(left: 4, bottom: 8),
              ),
              AppCard(
                child: Column(
                  children: children.map((child) => child).toList(),
                ),
              ),
            ],
          ),
        )
        .animate(delay: Duration(milliseconds: index * 100))
        .fadeIn(duration: 300.ms)
        .slideY(begin: 0.2, end: 0);
  }
}

class _SettingsRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final Widget trailing;

  const _SettingsRow({
    required this.icon,
    required this.label,
    required this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Icon(icon, size: 18, color: context.mutedFg),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: GoogleFonts.plusJakartaSans(
                color: context.fg,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          trailing,
        ],
      ),
    );
  }
}
