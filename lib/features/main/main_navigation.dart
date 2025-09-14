import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:skillforge/features/home/refined_home_view.dart';
import 'package:skillforge/features/advisor/modern_advisor_view.dart';
import 'package:skillforge/features/settings/settings_view.dart';
import 'package:skillforge/theme/refined_theme.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const RefinedHomeView(),
        const ModernAdvisorView(),
    const SettingsView(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          border: Border(
            top: BorderSide(color: Theme.of(context).dividerColor, width: 1),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.transparent,
          elevation: 0,
          selectedItemColor: Theme.of(context).colorScheme.primary,
          unselectedItemColor: Theme.of(context).colorScheme.onSurfaceVariant,
          selectedLabelStyle: RefinedTheme.caption.copyWith(
            fontWeight: FontWeight.w600,
            color: Theme.of(context).colorScheme.primary,
          ),
          unselectedLabelStyle: RefinedTheme.caption.copyWith(
            fontWeight: FontWeight.w400,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          items: [
            BottomNavigationBarItem(
              icon: _buildNavIcon(PhosphorIcons.house(), 0),
              activeIcon: _buildActiveNavIcon(PhosphorIcons.house(), 0),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: _buildNavIcon(PhosphorIcons.chatCircle(), 1),
              activeIcon: _buildActiveNavIcon(PhosphorIcons.chatCircle(), 1),
              label: 'Climbly',
            ),
            BottomNavigationBarItem(
              icon: _buildNavIcon(PhosphorIcons.gear(), 2),
              activeIcon: _buildActiveNavIcon(PhosphorIcons.gear(), 2),
              label: 'Settings',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavIcon(IconData icon, int index) {
    return PhosphorIcon(
      icon,
      color: _currentIndex == index ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.onSurfaceVariant,
      size: 24,
    );
  }

  Widget _buildActiveNavIcon(IconData icon, int index) {
    return PhosphorIcon(
      icon,
      color: Theme.of(context).colorScheme.primary,
      size: 24,
    );
  }
}
