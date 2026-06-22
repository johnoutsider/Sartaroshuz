import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

import 'clients_screen.dart';
import 'dashboard_screen.dart';
import 'services_screen.dart';
import 'settings_screen.dart';

class BarberShell extends StatefulWidget {
  const BarberShell({super.key});

  @override
  State<BarberShell> createState() => _BarberShellState();
}

class _BarberShellState extends State<BarberShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final screens = const [
      DashboardScreen(),
      ClientsScreen(),
      ServicesScreen(),
      BarberSettingsScreen(),
    ];
    return Scaffold(
      body: screens[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          NavigationDestination(icon: const Icon(Icons.calendar_today_outlined), label: l10n.navDashboard),
          NavigationDestination(icon: const Icon(Icons.people_outline), label: l10n.navClients),
          NavigationDestination(icon: const Icon(Icons.content_cut), label: l10n.navServices),
          NavigationDestination(icon: const Icon(Icons.settings_outlined), label: l10n.navSettings),
        ],
      ),
    );
  }
}
