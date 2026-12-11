import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../widgets/common.dart';

/// Kerangka dengan bottom navigation: Beranda, Musim, Data, Grafik.
class ShellScreen extends StatelessWidget {
  const ShellScreen({super.key, required this.shell});
  final StatefulNavigationShell shell;

  static const _tabs = [
    ('nav_beranda', Icons.home_outlined, Icons.home, 'Beranda'),
    ('nav_musim', Icons.grass_outlined, Icons.grass, 'Musim'),
    ('nav_data', Icons.people_outline, Icons.people, 'Data'),
    ('nav_grafik', Icons.bar_chart_outlined, Icons.bar_chart, 'Grafik'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: (i) =>
            shell.goBranch(i, initialLocation: i == shell.currentIndex),
        destinations: [
          for (final t in _tabs)
            NavigationDestination(
              icon: Sid(t.$1, child: Icon(t.$2)),
              selectedIcon: Sid(t.$1, child: Icon(t.$3)),
              label: t.$4,
            ),
        ],
      ),
    );
  }
}
