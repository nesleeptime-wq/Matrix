import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:matrix/matrix.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/extensions/build_context_ext.dart';
import '../../../core/widgets/nexus_avatar.dart';
import '../../../providers/providers.dart';

class UserProfileScreen extends ConsumerWidget {
  final String userId;

  const UserProfileScreen({super.key, required this.userId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final matrix = ref.read(matrixServiceProvider);
    final client = matrix.client;
    final profile = client.getDirectChatFromUserId(userId);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Профиль'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert_rounded),
            onSelected: (value) {
              switch (value) {
                case 'block':
                  _confirmBlock(context, ref);
                  break;
                case 'report':
                  break;
              }
            },
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'block', child: Text('Заблокировать')),
              const PopupMenuItem(value: 'report', child: Text('Пожаловаться')),
            ],
          ),
        ],
      ),
      body: FutureBuilder(
        future: client.getProfileFromUserId(userId),
        builder: (context, snapshot) {
          final displayName = snapshot.data?.displayName ?? userId.split(':').first.replaceAll('@', '');
          final avatarUrl = snapshot.data?.avatarUrl;

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                const SizedBox(height: 32),

                // Avatar
                NexusAvatar(
                  uri: avatarUrl?.toString(),
                  name: displayName,
                  size: 96,
                ),
                const SizedBox(height: 16),

                // Name
                Text(
                  displayName,
                  style: NexusTypography.headlineMedium.copyWith(
                    color: context.textPrimary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),

                // User ID
                SelectableText(
                  userId,
                  style: NexusTypography.bodySmall.copyWith(
                    color: context.textTertiary,
                  ),
                ),
                const SizedBox(height: 24),

                // Action buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _ActionButton(
                      icon: Icons.chat_bubble_rounded,
                      label: 'Сообщение',
                      onTap: () async {
                        final roomId = profile;
                        if (roomId != null) {
                          Navigator.of(context).pop();
                          // Navigate to existing DM
                        } else {
                          // Create new DM
                          try {
                            await matrix.createDirectChat(userId);
                            if (context.mounted) Navigator.of(context).pop();
                          } catch (e) {
                            if (context.mounted) {
                              context.showSnackBar(
                                'Не удалось начать чат',
                                isError: true,
                              );
                            }
                          }
                        }
                      },
                    ),
                    const SizedBox(width: 24),
                    _ActionButton(
                      icon: Icons.phone_rounded,
                      label: 'Звонок',
                      onTap: () {
                        context.showSnackBar('Голосовые звонки скоро будут доступны');
                      },
                    ),
                    const SizedBox(width: 24),
                    _ActionButton(
                      icon: Icons.videocam_rounded,
                      label: 'Видео',
                      onTap: () {
                        context.showSnackBar('Видеозвонки скоро будут доступны');
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 32),

                // Info section
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: context.cardColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: context.borderColor,
                      width: 0.5,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Инфо',
                        style: NexusTypography.labelMedium.copyWith(
                          color: context.textTertiary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _InfoRow(
                        icon: Icons.alternate_email_rounded,
                        label: 'Matrix ID',
                        value: userId,
                      ),
                      const SizedBox(height: 12),
                      _InfoRow(
                        icon: Icons.dns_rounded,
                        label: 'Сервер',
                        value: userId.split(':').length > 1
                            ? userId.split(':').last
                            : 'Неизвестно',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Shared rooms
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: context.cardColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: context.borderColor,
                      width: 0.5,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Общие комнаты',
                        style: NexusTypography.labelMedium.copyWith(
                          color: context.textTertiary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ...client.rooms
                          .where((room) =>
                              room.getParticipants().any((u) => u.id == userId))
                          .take(5)
                          .map((room) => Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 4),
                                child: Row(
                                  children: [
                                    NexusAvatar(
                                      uri: room.avatar
                                          ?.getThumbnail(client,
                                              width: 36, height: 36)
                                          .toString(),
                                      name: room.getLocalizedDisplayname(),
                                      size: 32,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        room.getLocalizedDisplayname(),
                                        style: NexusTypography.bodyMedium,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              )),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          );
        },
      ),
    );
  }

  void _confirmBlock(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Заблокировать?'),
        content: Text(
            'Вы больше не будете получать сообщения от $userId. Вы можете разблокировать позже.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              final matrix = ref.read(matrixServiceProvider);
              matrix.client.ignoreUser(userId);
              context.showSnackBar('Пользователь заблокирован');
            },
            child: const Text('Заблокировать',
                style: TextStyle(color: NexusColors.error)),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Column(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: NexusColors.brand.withAlpha(20),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: NexusColors.brand, size: 24),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: NexusTypography.labelSmall.copyWith(
              color: context.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: context.textTertiary),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: NexusTypography.labelSmall
                    .copyWith(color: context.textTertiary)),
            const SizedBox(height: 2),
            Text(value, style: NexusTypography.bodySmall),
          ],
        ),
      ],
    );
  }
}
