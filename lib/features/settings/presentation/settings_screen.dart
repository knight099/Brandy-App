import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/oddcreator_theme.dart';
import '../../../providers/auth_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Settings', style: OddCreatorTypography.displayMedium),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          // ── Account Section ──
          _sectionLabel('Account'),
          Card(
            child: Column(
              children: [
                _settingsTile(
                  icon: Icons.person_outline,
                  title: 'Profile',
                  subtitle: 'Manage your name and email',
                  onTap: () {},
                ),
                const Divider(height: 1, indent: 56),
                _settingsTile(
                  icon: Icons.lock_outline,
                  title: 'Change Password',
                  subtitle: 'Update your login credentials',
                  onTap: () {},
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // ── Platforms Section ──
          _sectionLabel('Connected Platforms'),
          Card(
            child: Column(
              children: [
                _settingsTile(
                  icon: Icons.camera_alt_outlined,
                  title: 'Instagram',
                  subtitle: 'Manage connection & sync',
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: OddCreatorColors.mintGreen.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text('Linked', style: OddCreatorTypography.bodySmall.copyWith(color: OddCreatorColors.mintGreenDark, fontWeight: FontWeight.w600, fontSize: 10)),
                  ),
                  onTap: () {},
                ),
                const Divider(height: 1, indent: 56),
                _settingsTile(
                  icon: Icons.play_circle_outline,
                  title: 'YouTube',
                  subtitle: 'Manage connection & sync',
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: OddCreatorColors.offWhite,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: OddCreatorColors.cardBorder),
                    ),
                    child: Text('Connect', style: OddCreatorTypography.bodySmall.copyWith(fontWeight: FontWeight.w600, fontSize: 10)),
                  ),
                  onTap: () {},
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // ── Data & Privacy ──
          _sectionLabel('Data & Privacy'),
          Card(
            child: Column(
              children: [
                _settingsTile(
                  icon: Icons.sync_outlined,
                  title: 'Data Sync',
                  subtitle: 'Auto-sync every 6 hours',
                  trailing: Switch(
                    value: true,
                    onChanged: (val) {},
                    activeColor: OddCreatorColors.mintGreenDark,
                  ),
                  onTap: () {},
                ),
                const Divider(height: 1, indent: 56),
                _settingsTile(
                  icon: Icons.notifications_none_outlined,
                  title: 'Notifications',
                  subtitle: 'Daily digest & milestone alerts',
                  trailing: Switch(
                    value: true,
                    onChanged: (val) {},
                    activeColor: OddCreatorColors.mintGreenDark,
                  ),
                  onTap: () {},
                ),
                const Divider(height: 1, indent: 56),
                _settingsTile(
                  icon: Icons.delete_outline,
                  title: 'Delete Account',
                  subtitle: 'Permanently remove all data',
                  titleColor: OddCreatorColors.error,
                  onTap: () => _showDeleteConfirmation(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // ── About ──
          _sectionLabel('About'),
          Card(
            child: Column(
              children: [
                _settingsTile(
                  icon: Icons.info_outline,
                  title: 'About OddCreator',
                  subtitle: 'Version 1.0.0',
                  onTap: () {},
                ),
                const Divider(height: 1, indent: 56),
                _settingsTile(
                  icon: Icons.description_outlined,
                  title: 'Terms & Privacy',
                  onTap: () {},
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),

          // ── Logout ──
          SizedBox(
            width: double.infinity,
            height: 52,
            child: OutlinedButton.icon(
              onPressed: () {
                ref.read(authProvider.notifier).logout();
                context.go('/login');
              },
              icon: const Icon(Icons.logout_rounded, size: 18),
              label: const Text('Sign Out'),
              style: OutlinedButton.styleFrom(
                foregroundColor: OddCreatorColors.error,
                side: BorderSide(color: OddCreatorColors.error.withValues(alpha: 0.3)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: Text(
              'OddCreator AI v1.0.0 • Made for creators',
              style: OddCreatorTypography.bodySmall.copyWith(color: OddCreatorColors.textMuted),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, left: 4),
      child: Text(label, style: OddCreatorTypography.titleSmall.copyWith(color: OddCreatorColors.textMuted)),
    );
  }

  Widget _settingsTile({
    required IconData icon,
    required String title,
    String? subtitle,
    Widget? trailing,
    Color? titleColor,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: OddCreatorColors.offWhite,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 20, color: titleColor ?? OddCreatorColors.textSecondary),
      ),
      title: Text(title, style: OddCreatorTypography.bodyMedium.copyWith(fontWeight: FontWeight.w600, color: titleColor)),
      subtitle: subtitle != null ? Text(subtitle, style: OddCreatorTypography.bodySmall) : null,
      trailing: trailing ?? const Icon(Icons.chevron_right_rounded, color: OddCreatorColors.textMuted),
      onTap: onTap,
    );
  }

  void _showDeleteConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete Account?', style: OddCreatorTypography.titleLarge),
        content: Text(
          'This will permanently delete your account and all associated data. This action cannot be undone.',
          style: OddCreatorTypography.bodyMedium,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Delete', style: TextStyle(color: OddCreatorColors.error)),
          ),
        ],
      ),
    );
  }
}
