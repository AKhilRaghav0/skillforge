import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:skillforge/theme/refined_theme.dart';
import 'package:skillforge/widgets/refined/refined_card.dart';
import 'package:skillforge/widgets/refined/refined_button.dart';
import 'package:skillforge/providers/user_provider.dart';
import 'package:skillforge/providers/theme_provider.dart';
import 'package:skillforge/providers/settings_provider.dart';

class SettingsView extends StatelessWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Consumer2<UserProvider, ThemeProvider>(
          builder: (context, userProvider, themeProvider, child) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(context, themeProvider),
                  const SizedBox(height: 32),
                  _buildUserInfo(context, userProvider.userData, themeProvider),
                  const SizedBox(height: 24),
                  _buildSettingsOptions(context, themeProvider),
                  const SizedBox(height: 32),
                  _buildLogoutButton(context, themeProvider),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, ThemeProvider themeProvider) {
    final isDark = themeProvider.isDarkMode;
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isDark ? RefinedTheme.surfaceVariant : RefinedTheme.surfaceVariantLight,
            borderRadius: BorderRadius.circular(12),
          ),
          child: PhosphorIcon(
            PhosphorIcons.gear(),
            color: isDark ? RefinedTheme.textPrimary : RefinedTheme.textPrimaryLight,
            size: 20,
          ),
        ),
        const SizedBox(width: 16),
        Text(
          'Settings',
          style: RefinedTheme.title1.copyWith(
            color: isDark ? RefinedTheme.textPrimary : RefinedTheme.textPrimaryLight,
          ),
        ),
      ],
    );
  }

  Widget _buildUserInfo(BuildContext context, userData, ThemeProvider themeProvider) {
    final isDark = themeProvider.isDarkMode;
    return RefinedCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark ? RefinedTheme.surfaceVariant : RefinedTheme.surfaceVariantLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: PhosphorIcon(
                  PhosphorIcons.user(), 
                  color: isDark ? RefinedTheme.textSecondary : RefinedTheme.textSecondaryLight, 
                  size: 20
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      userData.name.isNotEmpty ? userData.name : 'User', 
                      style: RefinedTheme.title3.copyWith(
                        color: isDark ? RefinedTheme.textPrimary : RefinedTheme.textPrimaryLight,
                      )
                    ),
                    Text(
                      userData.currentRole.isNotEmpty ? userData.currentRole : 'No role specified',
                      style: RefinedTheme.subhead.copyWith(
                        color: isDark ? RefinedTheme.textSecondary : RefinedTheme.textSecondaryLight,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildInfoRow(context, 'Experience Level', userData.experienceLevel.isNotEmpty ? userData.experienceLevel : 'Not specified', themeProvider),
          _buildInfoRow(context, 'Target Roles', userData.targetRoles.isNotEmpty ? userData.targetRoles.join(', ') : 'None selected', themeProvider),
          _buildInfoRow(context, 'Time Horizon', userData.timeHorizon.isNotEmpty ? userData.timeHorizon : 'Not specified', themeProvider),
        ],
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, String label, String value, ThemeProvider themeProvider) {
    final isDark = themeProvider.isDarkMode;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label, 
              style: RefinedTheme.body.copyWith(
                color: isDark ? RefinedTheme.textMuted : RefinedTheme.textMutedLight, 
                fontWeight: FontWeight.w500
              )
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: RefinedTheme.body.copyWith(
                color: isDark ? RefinedTheme.textPrimary : RefinedTheme.textPrimaryLight
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsOptions(BuildContext context, ThemeProvider themeProvider) {
    final isDark = themeProvider.isDarkMode;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Preferences', 
          style: RefinedTheme.headline.copyWith(
            color: isDark ? RefinedTheme.textPrimary : RefinedTheme.textPrimaryLight,
          )
        ),
        const SizedBox(height: 16),
        _buildSettingsCard(context, [
          Consumer<ThemeProvider>(
            builder: (context, themeProvider, child) {
              return _buildSettingsItem(
                context,
                'Dark Mode',
                themeProvider.isDarkMode ? PhosphorIcons.moon() : PhosphorIcons.sun(),
                () {
                  themeProvider.toggleTheme();
                },
                trailing: Switch(
                  value: themeProvider.isDarkMode,
                  onChanged: (bool value) {
                    themeProvider.toggleTheme();
                  },
                ),
              );
            },
          ),
          Consumer<SettingsProvider>(
            builder: (context, settingsProvider, child) {
              return _buildSettingsItem(
                context,
                'Notifications',
                PhosphorIcons.bell(),
                () {
                  settingsProvider.setNotificationsEnabled(!settingsProvider.notificationsEnabled);
                },
                trailing: Switch(
                  value: settingsProvider.notificationsEnabled,
                  onChanged: (bool value) {
                    settingsProvider.setNotificationsEnabled(value);
                  },
                ),
              );
            },
          ),
          Consumer<SettingsProvider>(
            builder: (context, settingsProvider, child) {
              return _buildSettingsItem(
                context,
                'Haptic Feedback',
                PhosphorIcons.vibrate(),
                () {
                  settingsProvider.setHapticsEnabled(!settingsProvider.hapticsEnabled);
                },
                trailing: Switch(
                  value: settingsProvider.hapticsEnabled,
                  onChanged: (bool value) {
                    settingsProvider.setHapticsEnabled(value);
                  },
                ),
              );
            },
          ),
        ]),
        const SizedBox(height: 16),
        _buildSettingsCard(context, [
          _buildSettingsItem(
            context,
            'Edit Profile',
            PhosphorIcons.user(),
            () {},
          ),
          _buildSettingsItem(
            context,
            'Privacy & Security',
            PhosphorIcons.lock(),
            () {},
          ),
          _buildSettingsItem(
            context,
            'Help & Support',
            PhosphorIcons.question(),
            () {},
          ),
          _buildSettingsItem(
            context,
            'Export Data',
            PhosphorIcons.download(),
            () {},
          ),
        ]),
      ],
    );
  }

  Widget _buildSettingsCard(BuildContext context, List<Widget> children) {
    return RefinedCard(child: Column(children: children));
  }

  Widget _buildSettingsItem(BuildContext context, String title, IconData icon, VoidCallback onTap, {Widget? trailing}) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        final isDark = themeProvider.isDarkMode;
        return ListTile(
          leading: PhosphorIcon(
            icon, 
            color: isDark ? RefinedTheme.textSecondary : RefinedTheme.textSecondaryLight, 
            size: 20
          ),
          title: Text(
            title, 
            style: RefinedTheme.body.copyWith(
              color: isDark ? RefinedTheme.textPrimary : RefinedTheme.textPrimaryLight,
            )
          ),
          trailing: trailing ?? PhosphorIcon(
            PhosphorIcons.caretRight(), 
            color: isDark ? RefinedTheme.textMuted : RefinedTheme.textMutedLight, 
            size: 16
          ),
          onTap: onTap,
        );
      },
    );
  }

  Widget _buildLogoutButton(BuildContext context, ThemeProvider themeProvider) {
    return RefinedButton(
      text: 'Reset Profile',
      style: RefinedButtonStyle.secondary,
      size: RefinedButtonSize.large,
      onPressed: () async {
        await context.read<UserProvider>().clearUserData();
      },
      icon: PhosphorIcon(PhosphorIcons.signOut()),
      fullWidth: true,
    );
  }
}
