import 'package:appointment2/constant/app-color/app-color.dart';
import 'package:appointment2/screen/main-screen/tabs/calander-tab/calender-tab.dart';
import 'package:appointment2/screen/main-screen/tabs/chatbot_tab/chatbot_tab.dart';
import 'package:appointment2/screen/main-screen/tabs/home-tab/home-tab.dart';
import 'package:appointment2/screen/main-screen/tabs/profile-tab/profile-tab.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class _D {
  static const primary = Color(0xFF0A6E6E);
  static const gray    = Color(0xFF8FA9B2);
}

class MainScreen extends StatefulWidget {
  static String routeName = "mainscreen";
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    HomeTab(),
    CalenderTab(),
    ChatBotTab(),
    ProfileTab(),
  ];

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: _buildBottomNav(context),
    );
  }

  Widget _buildBottomNav(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF006060).withOpacity(0.08),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavItem(index: 0, icon: Icons.home_rounded,           label: l10n.navHome,     selectedIndex: _selectedIndex, onTap: _onItemTapped),
              _NavItem(index: 1, icon: Icons.calendar_month_rounded, label: l10n.navBookings, selectedIndex: _selectedIndex, onTap: _onItemTapped),
              _NavItem(index: 2, icon: Icons.smart_toy_rounded,      label: l10n.navChat,     selectedIndex: _selectedIndex, onTap: _onItemTapped),
              _NavItem(index: 3, icon: Icons.person_rounded,         label: l10n.navProfile,  selectedIndex: _selectedIndex, onTap: _onItemTapped),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final int        index;
  final IconData   icon;
  final String     label;
  final int        selectedIndex;
  final void Function(int) onTap;

  const _NavItem({
    required this.index,
    required this.icon,
    required this.label,
    required this.selectedIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool isSelected = index == selectedIndex;

    return GestureDetector(
      onTap: () => onTap(index),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color:        isSelected ? const Color(0xFFE6F4F4) : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected ? _D.primary : _D.gray,
              size:  22,
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              child: isSelected
                  ? Padding(
                padding: const EdgeInsets.only(left: 6),
                child: Text(
                  label,
                  style: const TextStyle(
                    color:      _D.primary,
                    fontWeight: FontWeight.w700,
                    fontSize:   13,
                  ),
                ),
              )
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }
}