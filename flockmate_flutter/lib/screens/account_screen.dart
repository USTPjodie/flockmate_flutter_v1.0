import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/theme_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/page_header.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final themeProvider = context.watch<ThemeProvider>();
    final isDark = themeProvider.isDark;
    final cardColor = isDark ? AppTheme.darkCard : AppTheme.white;
    final textColor = isDark ? AppTheme.darkText : AppTheme.nearlyBlack;
    final bgColor = isDark ? AppTheme.darkBackground : AppTheme.lightGray;

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Column(
          children: [
            PageHeader(
              title: 'Account',
              subtitle: 'Manage your profile and settings',
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                child: Column(
                  children: [
                    // Profile Card
                    Card(
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20)),
                      color: cardColor,
                      elevation: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Row(
                          children: [
                            Container(
                              width: 64,
                              height: 64,
                              decoration: BoxDecoration(
                                color: AppTheme.primary.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Icon(Icons.person_rounded,
                                  color: AppTheme.primary, size: 36),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(auth.displayName,
                                      style: TextStyle(
                                          fontFamily: AppTheme.fontName,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                          color: textColor)),
                                  const SizedBox(height: 4),
                                  Row(children: [
                                    Icon(Icons.email_outlined,
                                        size: 14, color: AppTheme.gray),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: Text(
                                          auth.user?.email ?? '',
                                          style: const TextStyle(
                                              fontFamily: AppTheme.fontName,
                                              fontSize: 12,
                                              color: AppTheme.gray),
                                          overflow: TextOverflow.ellipsis),
                                    ),
                                  ]),
                                  const SizedBox(height: 4),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: AppTheme.primary.withOpacity(0.12),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      (auth.role ?? 'user').toUpperCase(),
                                      style: const TextStyle(
                                          fontFamily: AppTheme.fontName,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: AppTheme.primary),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    // Settings Section
                    _SectionLabel('Account Settings', textColor: textColor),
                    const SizedBox(height: 8),
                    _SettingsTile(
                      icon: Icons.lock_outline_rounded,
                      title: 'Change Password',
                      subtitle: 'Update your password',
                      cardColor: cardColor,
                      textColor: textColor,
                      onTap: () {},
                    ),
                    _SettingsTile(
                      icon: Icons.notifications_outlined,
                      title: 'Notifications',
                      subtitle: 'Manage notification preferences',
                      cardColor: cardColor,
                      textColor: textColor,
                      onTap: () {},
                    ),
                    const SizedBox(height: 20),
                    _SectionLabel('App Settings', textColor: textColor),
                    const SizedBox(height: 8),
                    // Dark mode toggle
                    Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                      color: cardColor,
                      elevation: 1,
                      child: ListTile(
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppTheme.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            isDark
                                ? Icons.dark_mode_rounded
                                : Icons.light_mode_rounded,
                            color: AppTheme.primary,
                            size: 20,
                          ),
                        ),
                        title: Text('Dark Mode',
                            style: TextStyle(
                                fontFamily: AppTheme.fontName,
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                                color: textColor)),
                        subtitle: Text(
                            isDark ? 'Switch to light mode' : 'Switch to dark mode',
                            style: const TextStyle(
                                fontFamily: AppTheme.fontName,
                                fontSize: 12,
                                color: AppTheme.gray)),
                        trailing: Switch(
                          value: isDark,
                          onChanged: (v) => themeProvider.setDark(v),
                          activeColor: AppTheme.primary,
                        ),
                      ),
                    ),
                    _SettingsTile(
                      icon: Icons.info_outline_rounded,
                      title: 'About',
                      subtitle: 'Version 1.0.0 - Flockmate',
                      cardColor: cardColor,
                      textColor: textColor,
                      onTap: () {},
                    ),
                    const SizedBox(height: 24),
                    // Sign Out
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.gray,
                          foregroundColor: AppTheme.white,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                        ),
                        icon: const Icon(Icons.logout_rounded, size: 20),
                        label: const Text('Sign Out',
                            style: TextStyle(
                                fontFamily: AppTheme.fontName,
                                fontWeight: FontWeight.w600,
                                fontSize: 15)),
                        onPressed: () async {
                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (_) => AlertDialog(
                              title: const Text('Sign Out',
                                  style: TextStyle(
                                      fontFamily: AppTheme.fontName,
                                      fontWeight: FontWeight.bold)),
                              content: const Text('Are you sure you want to sign out?',
                                  style: TextStyle(fontFamily: AppTheme.fontName)),
                              actions: [
                                TextButton(
                                    onPressed: () => Navigator.pop(context, false),
                                    child: const Text('Cancel',
                                        style: TextStyle(
                                            fontFamily: AppTheme.fontName,
                                            color: AppTheme.gray))),
                                ElevatedButton(
                                    onPressed: () => Navigator.pop(context, true),
                                    child: const Text('Sign Out')),
                              ],
                            ),
                          );
                          if (confirm == true && context.mounted) {
                            context.read<AuthProvider>().signOut();
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  final Color? textColor;
  const _SectionLabel(this.text, {this.textColor});
  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.centerLeft,
        child: Text(text,
            style: TextStyle(
                fontFamily: AppTheme.fontName,
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: textColor ?? AppTheme.nearlyBlack)),
      );
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  final VoidCallback onTap;
  final Color? cardColor;
  final Color? textColor;
  const _SettingsTile(
      {required this.icon,
      required this.title,
      required this.subtitle,
      required this.onTap,
      this.cardColor,
      this.textColor});

  @override
  Widget build(BuildContext context) => Card(
        margin: const EdgeInsets.only(bottom: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        color: cardColor ?? AppTheme.white,
        elevation: 1,
        child: ListTile(
          onTap: onTap,
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
                color: AppTheme.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: AppTheme.primary, size: 20),
          ),
          title: Text(title,
              style: TextStyle(
                  fontFamily: AppTheme.fontName,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  color: textColor ?? AppTheme.nearlyBlack)),
          subtitle: Text(subtitle,
              style: const TextStyle(
                  fontFamily: AppTheme.fontName,
                  fontSize: 12,
                  color: AppTheme.gray)),
          trailing: const Icon(Icons.chevron_right_rounded,
              color: AppTheme.gray, size: 20),
        ),
      );
}
