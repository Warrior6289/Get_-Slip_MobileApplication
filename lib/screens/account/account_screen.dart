import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:get_slip_mobile_application/core/constants/app_colors.dart';
import 'package:get_slip_mobile_application/core/constants/app_strings.dart';
import 'package:get_slip_mobile_application/core/theme/app_theme.dart';
import 'package:get_slip_mobile_application/core/utils/date_formatters.dart';
import 'package:get_slip_mobile_application/providers/app_provider.dart';
import 'package:get_slip_mobile_application/screens/shell/main_shell.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, app, _) {
        final user = app.user;

        return ShellScaffold(
          title: AppStrings.account,
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: AppTheme.cardDecoration,
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 32,
                        backgroundColor:
                            AppColors.primaryPurple.withValues(alpha: 0.15),
                        child: Text(
                          user.name.isNotEmpty ? user.name[0] : 'U',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryPurple,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user.name,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              user.email,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                              ),
                            ),
                            Text(
                              'Member since ${DateFormatters.mediumDate(user.joinDate)}',
                              style: const TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _MenuCard(
                  items: [
                    _MenuItem(
                      icon: Icons.person_outline,
                      title: 'My Profile',
                      onTap: () {},
                    ),
                    _MenuItem(
                      icon: Icons.payment_outlined,
                      title: 'Payment Info',
                      subtitle: user.paypalEmail,
                      onTap: () {},
                    ),
                    _MenuItem(
                      icon: Icons.help_outline,
                      title: 'Help & Support',
                      onTap: () {},
                    ),
                    _MenuItem(
                      icon: Icons.info_outline,
                      title: AppStrings.howItWorks,
                      onTap: () => context.push('/how-it-works'),
                    ),
                    _MenuItem(
                      icon: Icons.people_outline,
                      title: AppStrings.inviteFriends,
                      badge: 'Get 2,000 pts',
                      onTap: () => context.push('/invite'),
                    ),
                    _MenuItem(
                      icon: Icons.settings_outlined,
                      title: 'Settings',
                      onTap: () {},
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _MenuCard(
                  items: [
                    _MenuItem(
                      icon: Icons.history,
                      title: AppStrings.pointsActivity,
                      onTap: () => context.push('/activity'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _MenuCard(
                  items: [
                    _MenuItem(
                      icon: Icons.logout,
                      title: AppStrings.logOut,
                      isDestructive: true,
                      onTap: () => _confirmLogout(context, app),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _confirmLogout(BuildContext context, AppProvider app) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Log Out'),
        content: const Text(
          'This will reset local data and restore demo content. Continue?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Log Out'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await app.logout();
      if (context.mounted) {
        context.go('/home');
      }
    }
  }
}

class _MenuCard extends StatelessWidget {
  const _MenuCard({required this.items});

  final List<_MenuItem> items;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: AppTheme.cardDecoration,
      child: Column(
        children: items
            .map(
              (item) => ListTile(
                leading: Icon(
                  item.icon,
                  color: item.isDestructive
                      ? Colors.red
                      : AppColors.textSecondary,
                ),
                title: Text(
                  item.title,
                  style: TextStyle(
                    color: item.isDestructive ? Colors.red : AppColors.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                subtitle: item.subtitle != null
                    ? Text(
                        item.subtitle!,
                        style: const TextStyle(fontSize: 12),
                      )
                    : null,
                trailing: item.badge != null
                    ? Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.goldLight,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          item.badge!,
                          style: const TextStyle(
                            color: AppColors.gold,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      )
                    : const Icon(Icons.chevron_right, color: AppColors.textMuted),
                onTap: item.onTap,
              ),
            )
            .toList(),
      ),
    );
  }
}

class _MenuItem {
  _MenuItem({
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.badge,
    this.isDestructive = false,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final String? badge;
  final VoidCallback onTap;
  final bool isDestructive;
}
