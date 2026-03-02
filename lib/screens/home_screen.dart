import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/grocery_store.dart';
import '../theme/app_theme.dart';
import 'shopping_screen.dart';
import 'lists_screen.dart';
import 'analytics_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 1; // start on Lists

  final _tabs = const [
    _TabItem(icon: Icons.shopping_cart_rounded, label: 'Shopping'),
    _TabItem(icon: Icons.list_alt_rounded, label: 'Lists'),
    _TabItem(icon: Icons.bar_chart_rounded, label: 'Analytics'),
    _TabItem(icon: Icons.settings_rounded, label: 'Settings'),
  ];

  @override
  Widget build(BuildContext context) {
    final store = context.watch<GroceryStore>();
    final dark = store.darkMode;

    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarBrightness: dark ? Brightness.dark : Brightness.light,
        statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
        systemNavigationBarColor: dark
            ? AppColors.cardDark
            : AppColors.cardLight,
        systemNavigationBarIconBrightness: dark
            ? Brightness.light
            : Brightness.dark,
      ),
    );

    final screens = [
      ShoppingScreen(onGoToLists: () => setState(() => _currentIndex = 1)),
      ListsScreen(
        onGoShopping: (listId) => () {
          store.setActiveList(listId);
          setState(() => _currentIndex = 0);
        },
      ),
      const AnalyticsScreen(),
      const SettingsScreen(),
    ];

    return Scaffold(
      backgroundColor: context.bg,
      body: SafeArea(
        child: Row(
          children: [
            _SideNav(
              currentIndex: _currentIndex,
              tabs: _tabs,
              onTap: (i) => setState(() => _currentIndex = i),
            ),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                transitionBuilder: (child, anim) => FadeTransition(
                  opacity: anim,
                  child: SlideTransition(
                    position:
                        Tween<Offset>(
                          begin: const Offset(0.03, 0),
                          end: Offset.zero,
                        ).animate(
                          CurvedAnimation(parent: anim, curve: Curves.easeOut),
                        ),
                    child: child,
                  ),
                ),
                child: KeyedSubtree(
                  key: ValueKey(_currentIndex),
                  child: screens[_currentIndex],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TabItem {
  final IconData icon;
  final String label;
  const _TabItem({required this.icon, required this.label});
}

class _SideNav extends StatelessWidget {
  final int currentIndex;
  final List<_TabItem> tabs;
  final ValueChanged<int> onTap;

  const _SideNav({
    required this.currentIndex,
    required this.tabs,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 80,
      decoration: BoxDecoration(
        color: context.cardColor,
        border: Border(
          right: BorderSide(color: context.borderColor, width: 0.5),
        ),
        boxShadow: [
          BoxShadow(
            color: context.fg.withValues(alpha: 0.06),
            blurRadius: 20,
            offset: const Offset(4, 0),
          ),
        ],
      ),
      child: SafeArea(
        right: false,
        child: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 12),
              ...tabs.asMap().entries.map((entry) {
                final i = entry.key;
                final tab = entry.value;
                final selected = i == currentIndex;
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: GestureDetector(
                    onTap: () => onTap(i),
                    behavior: HitTestBehavior.opaque,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: selected
                                  ? context.primary.withValues(alpha: 0.12)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              tab.icon,
                              size: 24,
                              color: selected
                                  ? context.primary
                                  : context.mutedFg,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            tab.label,
                            style: GoogleFonts.plusJakartaSans(
                              color: selected
                                  ? context.primary
                                  : context.mutedFg,
                              fontSize: 10,
                              fontWeight: selected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                            textAlign: TextAlign.center,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}
