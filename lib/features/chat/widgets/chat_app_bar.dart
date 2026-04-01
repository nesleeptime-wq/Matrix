import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:matrix/matrix.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/extensions/build_context_ext.dart';
import '../../../core/widgets/nexus_avatar.dart';
import '../../../providers/providers.dart';
import 'typing_indicator.dart';

class ChatAppBar extends ConsumerWidget implements PreferredSizeWidget {
  final Room room;

  const ChatAppBar({super.key, required this.room});

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final matrix = ref.read(matrixServiceProvider);
    final displayName = room.getLocalizedDisplayname();

    // Avatar: fall back to other user's avatar for DMs
    String? avatarUrl;
    if (room.avatar != null) {
      avatarUrl = matrix.thumbnailUri(room.avatar, width: 96, height: 96)?.toString();
    } else if (room.isDirectChat) {
      final directUserId = room.directChatMatrixID;
      if (directUserId != null) {
        try {
          final user = room.unsafeGetUserFromMemoryOrFallback(directUserId);
          if (user.avatarUrl != null) {
            avatarUrl = matrix.thumbnailUri(user.avatarUrl, width: 96, height: 96)?.toString();
          }
        } catch (_) {}
      }
    }

    final memberCount = room.summary.mJoinedMemberCount ?? room.getParticipants().length;
    final isDirectChat = room.isDirectChat;

    // Typing users
    final typingUsers = room.typingUsers
        .where((u) => u.id != room.client.userID)
        .toList();

    // Online status for DM
    CachedPresence? presence;
    if (isDirectChat && room.directChatMatrixID != null) {
      try {
        // ignore: deprecated_member_use
        presence = room.client.presences[room.directChatMatrixID!];
      } catch (_) {}
    }

    // Subtitle logic: typing > online status > member count
    Widget subtitleWidget;
    if (typingUsers.isNotEmpty) {
      subtitleWidget = Row(
        children: [
          const TypingDots(),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              _typingText(typingUsers),
              style: NexusTypography.bodySmall.copyWith(
                color: NexusColors.brand,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      );
    } else if (isDirectChat && presence != null && presence.currentlyActive == true) {
      subtitleWidget = Text(
        'в сети',
        style: NexusTypography.bodySmall.copyWith(
          color: NexusColors.online,
        ),
        maxLines: 1,
      );
    } else if (isDirectChat && presence != null && presence.lastActiveTimestamp != null) {
      subtitleWidget = Text(
        _lastSeenText(presence.lastActiveTimestamp!),
        style: NexusTypography.bodySmall.copyWith(
          color: context.textTertiary,
        ),
        maxLines: 1,
      );
    } else if (isDirectChat) {
      final directUser = room.directChatMatrixID;
      subtitleWidget = Text(
        directUser ?? 'Личное сообщение',
        style: NexusTypography.bodySmall.copyWith(
          color: context.textTertiary,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    } else {
      subtitleWidget = Text(
        '$memberCount участник(ов)',
        style: NexusTypography.bodySmall.copyWith(
          color: context.textTertiary,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    }

    return AppBar(
      titleSpacing: 0,
      leading: IconButton(
        onPressed: () => context.pop(),
        icon: const Icon(Icons.arrow_back_rounded),
      ),
      title: InkWell(
        onTap: () => context.push('/room-info/${room.id}'),
        borderRadius: BorderRadius.circular(8),
        child: Row(
          children: [
            NexusAvatar(
              uri: avatarUrl,
              name: displayName,
              size: 40,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    displayName,
                    style: NexusTypography.titleMedium.copyWith(
                      color: context.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitleWidget,
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [
        IconButton(
          onPressed: () {
            // TODO: voice call
          },
          icon: const Icon(Icons.call_rounded, size: 22),
        ),
        PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert_rounded),
          onSelected: (value) {
            switch (value) {
              case 'info':
                context.push('/room-info/${room.id}');
              case 'search':
                context.push('/search');
              case 'mute':
                room.setPushRuleState(
                  room.pushRuleState == PushRuleState.notify
                      ? PushRuleState.mentionsOnly
                      : PushRuleState.notify,
                );
              case 'leave':
                _confirmLeave(context, room);
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'info',
              child: ListTile(
                leading: Icon(Icons.info_outline_rounded),
                title: Text('Инфо о комнате'),
                dense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
            const PopupMenuItem(
              value: 'search',
              child: ListTile(
                leading: Icon(Icons.search_rounded),
                title: Text('Поиск'),
                dense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
            PopupMenuItem(
              value: 'mute',
              child: ListTile(
                leading: Icon(
                  room.pushRuleState == PushRuleState.notify
                      ? Icons.volume_off_rounded
                      : Icons.volume_up_rounded,
                ),
                title: Text(
                  room.pushRuleState == PushRuleState.notify
                      ? 'Заглушить'
                      : 'Включить звук',
                ),
                dense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
            const PopupMenuItem(
              value: 'leave',
              child: ListTile(
                leading:
                    Icon(Icons.exit_to_app_rounded, color: NexusColors.error),
                title: Text('Выйти', style: TextStyle(color: NexusColors.error)),
                dense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _confirmLeave(BuildContext context, Room room) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Покинуть чат?'),
        content: Text(
            'Вы уверены, что хотите покинуть "${room.getLocalizedDisplayname()}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () {
              room.leave();
              Navigator.pop(ctx);
              context.go('/');
            },
            child: const Text('Выйти',
                style: TextStyle(color: NexusColors.error)),
          ),
        ],
      ),
    );
  }

  String _typingText(List<User> users) {
    if (users.length == 1) return '${users.first.calcDisplayname()} печатает...';
    if (users.length == 2) {
      return '${users[0].calcDisplayname()} и ${users[1].calcDisplayname()} печатают...';
    }
    return '${users.length} человек печатают...';
  }

  String _lastSeenText(DateTime lastActive) {
    final diff = DateTime.now().difference(lastActive);
    if (diff.inMinutes < 1) return 'был(а) только что';
    if (diff.inMinutes < 60) return 'был(а) ${diff.inMinutes} мин. назад';
    if (diff.inHours < 24) return 'был(а) ${diff.inHours} ч. назад';
    if (diff.inDays < 7) return 'был(а) ${diff.inDays} дн. назад';
    return 'был(а) давно';
  }
}
