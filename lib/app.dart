import 'package:flutter/material.dart';
import 'constants/theme.dart';
import 'screens/home_screen.dart';
import 'screens/search_screen.dart';
import 'screens/stats_screen.dart';
import 'widgets/enrichment_banner.dart';

class FolioApp extends StatelessWidget {
  const FolioApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Folio',
        debugShowCheckedModeBanner: false,
        theme: folioTheme(),
        home: const _RootShell(),
      );
}

class _RootShell extends StatefulWidget {
  const _RootShell();

  @override
  State<_RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<_RootShell> {
  int _currentIndex = 0;

  static const _screens = [
    HomeScreen(),
    SearchScreen(),
    StatsScreen(),
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Column(
            children: [
              Expanded(child: IndexedStack(
                index: _currentIndex,
                children: _screens,
              )),
              const EnrichmentBanner(),
            ]
        ), 
        bottomNavigationBar: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: (i) => setState(() => _currentIndex = i),
          destinations: const [
            NavigationDestination(
              icon:          Icon(Icons.menu_book_outlined),
              selectedIcon:  Icon(Icons.menu_book, color: kPrimary),
              label:         'Library',
            ),
            NavigationDestination(
              icon:          Icon(Icons.add_circle_outline),
              selectedIcon:  Icon(Icons.add_circle, color: kPrimary),
              label:         'Add',
            ),
            NavigationDestination(
              icon:          Icon(Icons.bar_chart_outlined),
              selectedIcon:  Icon(Icons.bar_chart, color: kPrimary),
              label:         'Stats',
            ),
          ],
        ),
      );
}
