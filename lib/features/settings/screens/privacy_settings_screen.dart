import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/extensions/build_context_ext.dart';
import '../../../providers/providers.dart';

class PrivacySettingsScreen extends ConsumerStatefulWidget {
  const PrivacySettingsScreen({super.key});

  @override
  ConsumerState<PrivacySettingsScreen> createState() =>
      _PrivacySettingsScreenState();
}

class _PrivacySettingsScreenState
    extends ConsumerState<PrivacySettingsScreen> {
  bool _sendReadReceipts = true;
  bool _sendTypingNotifications = true;
  bool _allowDirectMessages = true;
  bool _showOnlineStatus = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Приватность'),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        children: [
          // Encryption info
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  NexusColors.success.withAlpha(20),
                  NexusColors.success.withAlpha(8),
                ],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                  color: NexusColors.success.withAlpha(60), width: 0.5),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: NexusColors.success.withAlpha(30),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.shield_rounded,
                      color: NexusColors.success, size: 24),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Сквозное шифрование',
                        style: NexusTypography.titleSmall.copyWith(
                          color: NexusColors.success,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Ваши сообщения зашифрованы. Только вы и получатель можете их прочитать.',
                        style: NexusTypography.bodySmall.copyWith(
                          color: context.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Privacy
          _SectionHeader('Приватность'),
          _ToggleTile(
            icon: Icons.done_all_rounded,
            title: 'Уведомления о прочтении',
            subtitle: 'Показывать, когда вы прочитали сообщения',
            value: _sendReadReceipts,
            onChanged: (v) => setState(() => _sendReadReceipts = v),
          ),
          _ToggleTile(
            icon: Icons.edit_rounded,
            title: 'Индикатор набора',
            subtitle: 'Показывать, когда вы пишете',
            value: _sendTypingNotifications,
            onChanged: (v) => setState(() => _sendTypingNotifications = v),
          ),
          _ToggleTile(
            icon: Icons.circle_rounded,
            title: 'Статус онлайн',
            subtitle: 'Показывать, когда вы в сети',
            value: _showOnlineStatus,
            onChanged: (v) => setState(() => _showOnlineStatus = v),
          ),
          _ToggleTile(
            icon: Icons.chat_bubble_outline_rounded,
            title: 'Личные сообщения',
            subtitle: 'Разрешить любому писать вам',
            value: _allowDirectMessages,
            onChanged: (v) => setState(() => _allowDirectMessages = v),
          ),
          const SizedBox(height: 20),

          // Security
          _SectionHeader('Безопасность'),
          _ActionTile(
            icon: Icons.vpn_key_rounded,
            title: 'Перекрестная подпись',
            subtitle: 'Подтвердить личность на других устройствах',
            onTap: () {
              context.showSnackBar('Настройка скоро будет доступна');
            },
          ),
          _ActionTile(
            icon: Icons.backup_rounded,
            title: 'Резервное копирование ключей',
            subtitle: 'Сохранить ключи шифрования',
            onTap: () {
              context.showSnackBar('Резервное копирование скоро будет доступно');
            },
          ),
          _ActionTile(
            icon: Icons.key_rounded,
            title: 'Экспорт ключей',
            subtitle: 'Экспортировать ключи комнат',
            onTap: () {
              context.showSnackBar('Экспорт ключей скоро будет доступен');
            },
          ),
          const SizedBox(height: 20),

          // Blocked users
          _SectionHeader('Заблокированные'),
          Container(
            decoration: BoxDecoration(
              color: context.cardColor,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: context.borderColor, width: 0.5),
            ),
            child: Builder(
              builder: (context) {
                final matrix = ref.read(matrixServiceProvider);
                final ignored = matrix.client.ignoredUsers;

                if (ignored.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.all(20),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(Icons.block_rounded,
                              color: context.textTertiary, size: 32),
                          const SizedBox(height: 8),
                          Text(
                            'Нет заблокированных',
                            style: NexusTypography.bodyMedium.copyWith(
                              color: context.textTertiary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return Column(
                  children: ignored.map((uid) {
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: NexusColors.error.withAlpha(20),
                        child: const Icon(Icons.person_off_rounded,
                            color: NexusColors.error, size: 20),
                      ),
                      title: Text(uid, style: NexusTypography.bodyMedium),
                      trailing: TextButton(
                        onPressed: () async {
                          try {
                            await matrix.client.unignoreUser(uid);
                            setState(() {});
                            if (mounted) {
                              context.showSnackBar('$uid разблокирован');
                            }
                          } catch (e) {
                            if (mounted) {
                              context.showSnackBar('Не удалось разблокировать',
                                  isError: true);
                            }
                          }
                        },
                        child: const Text('Разблокировать'),
                      ),
                      contentPadding:
                          const EdgeInsets.symmetric(horizontal: 16),
                    );
                  }).toList(),
                );
              },
            ),
          ),
          const SizedBox(height: 32),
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
      padding: const EdgeInsets.only(left: 4, bottom: 8),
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

class _ToggleTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _ToggleTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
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
      subtitle: Text(subtitle,
          style: NexusTypography.bodySmall.copyWith(
              color: context.textTertiary)),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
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
      subtitle: Text(subtitle,
          style: NexusTypography.bodySmall.copyWith(
              color: context.textTertiary)),
      trailing: Icon(Icons.chevron_right_rounded,
          color: context.textTertiary, size: 20),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
    );
  }
}
