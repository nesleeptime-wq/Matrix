import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/extensions/build_context_ext.dart';
import '../../../core/widgets/nexus_avatar.dart';
import '../../../providers/providers.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final matrix = ref.read(matrixServiceProvider);
    final displayName = matrix.displayName;
    final userId = matrix.userId ?? '';
    final avatarUrl = matrix.avatarUrlString();

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              const SizedBox(height: 24),

              // Profile card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      NexusColors.brand.withAlpha(context.isDark ? 40 : 20),
                      NexusColors.accent.withAlpha(context.isDark ? 20 : 10),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: NexusColors.brand.withAlpha(40),
                    width: 0.5,
                  ),
                ),
                child: Column(
                  children: [
                    NexusAvatar(
                      uri: avatarUrl,
                      name: displayName,
                      size: 80,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      displayName,
                      style: NexusTypography.headlineMedium.copyWith(
                        color: context.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      userId,
                      style: NexusTypography.bodySmall.copyWith(
                        color: context.textTertiary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: () {
                        // TODO: edit profile
                      },
                      icon: const Icon(Icons.edit_rounded, size: 18),
                      label: const Text('Редактировать'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Menu sections
              _ProfileSection(
                title: 'Основное',
                items: [
                  _MenuItem(
                    icon: Icons.palette_rounded,
                    title: 'Внешний вид',
                    subtitle: 'Тема, цвета, шрифты',
                    onTap: () => context.push('/settings/appearance'),
                  ),
                  _MenuItem(
                    icon: Icons.notifications_rounded,
                    title: 'Уведомления',
                    subtitle: 'Звук, значки, оповещения',
                    onTap: () => context.push('/settings/notifications'),
                  ),
                  _MenuItem(
                    icon: Icons.lock_rounded,
                    title: 'Приватность',
                    subtitle: 'Шифрование, заблокированные',
                    onTap: () => context.push('/settings/privacy'),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              _ProfileSection(
                title: 'Аккаунт',
                items: [
                  _MenuItem(
                    icon: Icons.person_rounded,
                    title: 'Настройки аккаунта',
                    subtitle: 'Логин, почта, пароль',
                    onTap: () => context.push('/settings/account'),
                  ),
                  _MenuItem(
                    icon: Icons.devices_rounded,
                    title: 'Активные сессии',
                    subtitle: 'Управление устройствами',
                    onTap: () => context.push('/settings/sessions'),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              _ProfileSection(
                title: 'О приложении',
                items: [
                  _MenuItem(
                    icon: Icons.info_outline_rounded,
                    title: 'О Nexus',
                    subtitle: 'Версия, лицензии',
                    onTap: () => _showAbout(context),
                  ),
                  _MenuItem(
                    icon: Icons.help_outline_rounded,
                    title: 'Помощь',
                    subtitle: 'FAQ, обратная связь',
                    onTap: () {},
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Logout
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _confirmLogout(context, ref),
                  icon: const Icon(Icons.logout_rounded,
                      color: NexusColors.error, size: 20),
                  label: Text(
                    'Выйти',
                    style: NexusTypography.labelLarge
                        .copyWith(color: NexusColors.error),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: NexusColors.error.withAlpha(100)),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  void _confirmLogout(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Выйти?'),
        content: const Text(
            'Вам потребуется снова войти для доступа к сообщениям.'),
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

  void _showAbout(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'Nexus',
      applicationVersion: '1.0.0',
      applicationLegalese: '© 2026 Nexus\nPowered by Matrix',
      applicationIcon: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          gradient: NexusColors.brandGradient,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Center(
          child: Text('N',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w800)),
        ),
      ),
    );
  }
}

class _ProfileSection extends StatelessWidget {
  final String title;
  final List<_MenuItem> items;

  const _ProfileSection({required this.title, required this.items});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            title,
            style: NexusTypography.labelMedium.copyWith(
              color: context.textTertiary,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.8,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: context.cardColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: context.borderColor, width: 0.5),
          ),
          child: Column(
            children: items.asMap().entries.map((entry) {
              final i = entry.key;
              final item = entry.value;
              return Column(
                children: [
                  if (i > 0)
                    Divider(
                      height: 0.5,
                      indent: 56,
                      color: context.dividerColor,
                    ),
                  ListTile(
                    leading: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: NexusColors.brand.withAlpha(20),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(item.icon, size: 20, color: NexusColors.brand),
                    ),
                    title: Text(item.title),
                    subtitle:
                        item.subtitle != null ? Text(item.subtitle!) : null,
                    trailing: Icon(Icons.chevron_right_rounded,
                        color: context.textTertiary, size: 20),
                    onTap: item.onTap,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

class _MenuItem {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  const _MenuItem({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.onTap,
  });
}
