import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:social_sync/screens/accounts/accounts_screen.dart';
import 'package:social_sync/screens/analytics/analytics_screen.dart';
import 'package:social_sync/screens/dashboard/dashboard_screen.dart.dart';
import 'package:social_sync/screens/posts/posts_screen.dart';
import 'package:social_sync/screens/profile/profile.dart';
import 'package:social_sync/theme/app_theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const DashboardScreen(),
    const AccountsScreen(),
    const PostsScreen(),
    const AnalyticsScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: Stack(
        children: [
          // Background to ensure dark glass look across tabs
          Container(color: AppTheme.background),
          
          // Current Screen
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (child, animation) {
              return FadeTransition(opacity: animation, child: child);
            },
            child: _screens[_currentIndex],
          ),
          
          // Floating Glass Bottom Nav
          Positioned(
            bottom: 24,
            left: 24,
            right: 24,
            child: SafeArea(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(32),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 25, sigmaY: 25),
                  child: Container(
                    height: 72,
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceLight.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(32),
                      border: Border.all(color: Colors.white.withOpacity(0.1), width: 1),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildNavItem(0, Icons.grid_view_rounded, 'Dashboard'),
                        _buildNavItem(1, Icons.people_alt_rounded, 'Accounts'),
                        _buildNavItem(2, Icons.schedule_rounded, 'Posts'),
                        _buildNavItem(3, Icons.analytics_outlined, 'Analytics'),
                        _buildNavItem(4, Icons.person_outline_rounded, 'Profile'),
                      ],
                    ),
                  ),
                ),
              ),
            ).animate().slideY(begin: 1.5, duration: 800.ms, curve: Curves.easeOutBack),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label) {
    final isSelected = _currentIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _currentIndex = index),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
        padding: EdgeInsets.symmetric(horizontal: isSelected ? 16 : 8, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primary.withOpacity(0.2) : Colors.transparent,
          borderRadius: BorderRadius.circular(24),
          border: isSelected 
              ? Border.all(color: AppTheme.primary.withOpacity(0.5))
              : Border.all(color: Colors.transparent),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected ? AppTheme.primaryAccent : AppTheme.textSecondary,
              size: 24,
            ),
            if (isSelected) ...[
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.fade,
                  softWrap: false,
                  style: const TextStyle(
                    color: AppTheme.primaryAccent,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ).animate().fade().scaleX(alignment: Alignment.centerLeft),
              ),
            ]
          ],
        ),
      ),
    );
  }
}
