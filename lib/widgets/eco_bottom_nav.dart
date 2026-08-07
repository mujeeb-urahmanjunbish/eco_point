import 'package:flutter/material.dart';
import '../utils/constants.dart';

class EcoBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const EcoBottomNav({super.key, required this.currentIndex, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final destinations = <_NavDestination>[
      _NavDestination(Icons.home_rounded, 'Home'),
      _NavDestination(Icons.qr_code_scanner_rounded, 'Scan'),
      _NavDestination(Icons.recycling_rounded, 'Bins'),
      _NavDestination(Icons.card_giftcard_rounded, 'Rewards'),
      _NavDestination(Icons.person_rounded, 'Profile'),
    ];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 24,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: NavigationBar(
          selectedIndex: currentIndex,
          onDestinationSelected: onTap,
          backgroundColor: Colors.transparent,
          indicatorColor: kLightGreen,
          labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
          destinations: destinations
              .map(
                (item) => NavigationDestination(
                  icon: Icon(item.icon, color: kDarkGreen),
                  selectedIcon: Icon(item.icon, color: kPrimaryGreen),
                  label: item.label,
                ),
              )
              .toList(),
        ),
      ),
    );
  }
}

class _NavDestination {
  final IconData icon;
  final String label;

  const _NavDestination(this.icon, this.label);
}
