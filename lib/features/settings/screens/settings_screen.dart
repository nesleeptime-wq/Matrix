import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/extensions/build_context_ext.dart';
import '../../../core/widgets/nexus_avatar.dart';
import '../../../providers/providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final matrix = ref.read(matrixServiceProvider);
    final displayName = matrix.displayName;
    final userId = matrix.userId ?? '';
    final avatarUrl = matrix.avatarUrlString();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Настройки'),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        children: [
          // Profile header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: context.cardColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: context.borderColor, width: 0.5),
            ),
            child: Row(
              children: [
                NexusAvatar(
                  uri: avatarUrl,
                  name: displayName,
                  size: 52,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        displayName,
                        style: NexusTypography.titleMedium
                            .copyWith(color: context.textPrimary),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        userId,
                        style: NexusTypography.bodySmall
                            .copyWith(color: context.textTertiary),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () {
                    // TODO: edit profile
                  },
                  icon: const Icon(Icons.edit_rounded, size: 20),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // General section
          _SectionHeader('Общее'),
          _SettingsTile(
            icon: Icons.palette_rounded,
            title: 'Внешний вид',
            subtitle: 'Тема, цвета, шрифты',
            onTap: () => context.push('/settings/appearance'),
          ),
          _SettingsTile(
            icon: Icons.notifications_rounded,
            title: 'Уведомления',
            subtitle: 'Звук, значки, оповещения',
            onTap: () => context.push('/settings/notifications'),
          ),
          _SettingsTile(
            icon: Icons.language_rounded,
            title: 'Язык',
            subtitle: 'Русский',
            onTap: () {},
          ),
          const SizedBox(height: 16),

          // Security section
          _SectionHeader('Безопасность'),
          _SettingsTile(
            icon: Icons.lock_rounded,
            title: 'Приватность',
            subtitle: 'Шифрование, уведомления о прочтении',
            onTap: () => context.push('/settings/privacy'),
          ),
          _SettingsTile(
            icon: Icons.devices_rounded,
            title: 'Активные сессии',
            subtitle: 'Управление устройствами',
            onTap: () => context.push('/settings/sessions'),
          ),
          const SizedBox(height: 16),

          // Account section
          _SectionHeader('Аккаунт'),
          _SettingsTile(
            icon: Icons.person_rounded,
            title: 'Аккаунт',
            subtitle: 'Пароль, деактивация',
            onTap: () => context.push('/settings/account'),
          ),
          const SizedBox(height: 16),

          // About section
          _SectionHeader('О приложении'),
          _SettingsTile(
            icon: Icons.info_outline_rounded,
            title: 'О Nexus',
            subtitle: 'v1.0.0',
            onTap: () {
              showAboutDialog(
                context: context,
                applicationName: 'Nexus',
                applicationVersion: '1.0.0',
                applicationLegalese: '© 2026 Nexus\nНа базе Matrix',
              );
            },
          ),
          _SettingsTile(
            icon: Icons.description_rounded,
            title: 'Лицензии',
            onTap: () => showLicensePage(
              context: context,
              applicationName: 'Nexus',
              applicationVersion: '1.0.0',
            ),
          ),
          const SizedBox(height: 24),

          // Logout
          Center(
            child: TextButton.icon(
              onPressed: () => _confirmLogout(context, ref),
              icon:
                  const Icon(Icons.logout_rounded, color: NexusColors.error, size: 20),
              label: Text(
                'Выйти',
                style: NexusTypography.labelLarge
                    .copyWith(color: NexusColors.error),
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  void _confirmLogout(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Выйти?'),
        content: const Text(
            'Вам понадобится снова войти для доступа к сообщениям.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              ref.read(authStatusProvider.notifier).logout();
            },
            child: const Text('Выйти',
                style: TextStyle(color: NexusColors.error)),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 6),
      child: Text(
        title.toUpperCase(),
        style: NexusTypography.labelSmall.copyWith(
          color: context.textTertiary,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.0,
        ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final Widget? trailing;

  const _SettingsTile({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: NexusColors.brand.withAlpha(20),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 20, color: NexusColors.brand),
      ),
      title: Text(title, style: NexusTypography.bodyMedium),
      subtitle: subtitle != null
          ? Text(subtitle!,
              style: NexusTypography.bodySmall
                  .copyWith(color: context.textTertiary))
          : null,
      trailing: trailing ??
          Icon(Icons.chevron_right_rounded,
              color: context.textTertiary, size: 20),
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
    );
  }
}
