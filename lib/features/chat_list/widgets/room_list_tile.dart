import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:matrix/matrix.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/extensions/build_context_ext.dart';
import '../../../core/extensions/datetime_ext.dart';
import '../../../core/widgets/nexus_avatar.dart';
import '../../../providers/providers.dart';

class RoomListTile extends ConsumerWidget {
  final Room room;

  const RoomListTile({super.key, required this.room});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final matrix = ref.read(matrixServiceProvider);
    final displayName = room.getLocalizedDisplayname();
    final lastEvent = room.lastEvent;
    final unreadCount = room.notificationCount;
    final isUnread = unreadCount > 0 || room.isUnreadOrInvited;
    final isMuted = room.pushRuleState != PushRuleState.notify;

    // For DMs without room avatar, fall back to other user's avatar
    String? avatarUrl;
    if (room.avatar != null) {
      avatarUrl = matrix.thumbnailUri(room.avatar)?.toString();
    } else if (room.isDirectChat) {
      final directUserId = room.directChatMatrixID;
      if (directUserId != null) {
        try {
          final user = room.unsafeGetUserFromMemoryOrFallback(directUserId);
          if (user.avatarUrl != null) {
            avatarUrl = matrix.thumbnailUri(user.avatarUrl)?.toString();
          }
        } catch (_) {}
      }
    }

    // Check actual online presence for DMs
    bool isOnline = false;
    if (room.isDirectChat && room.directChatMatrixID != null) {
      try {
        // ignore: deprecated_member_use
        final presence = matrix.client.presences[room.directChatMatrixID!];
        isOnline = presence?.currentlyActive == true;
      } catch (_) {}
    }

    return InkWell(
      onTap: () => context.push('/chat/${room.id}'),
      onLongPress: () => _showRoomContextMenu(context, room),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            // Avatar
            NexusAvatar(
              uri: avatarUrl,
              name: displayName,
              size: 54,
              showPresence: room.isDirectChat && isOnline,
              presenceColor: room.isDirectChat ? NexusColors.online : null,
            ),
            const SizedBox(width: 14),

            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Name & time
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          displayName,
                          style: NexusTypography.titleMedium.copyWith(
                            color: context.textPrimary,
                            fontWeight:
                                isUnread ? FontWeight.w700 : FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (lastEvent != null)
                        Text(
                          lastEvent.originServerTs.chatListTimestamp,
                          style: NexusTypography.labelSmall.copyWith(
                            color: isUnread
                                ? NexusColors.brand
                                : context.textTertiary,
                            fontWeight:
                                isUnread ? FontWeight.w600 : FontWeight.w400,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),

                  // Last message & badge
                  Row(
                    children: [
                      if (isMuted) ...[
                        Icon(Icons.volume_off_rounded,
                            size: 14, color: context.textTertiary),
                        const SizedBox(width: 4),
                      ],
                      Expanded(
                        child: Text(
                          _lastMessagePreview(lastEvent),
                          style: NexusTypography.bodySmall.copyWith(
                            color: isUnread
                                ? context.textSecondary
                                : context.textTertiary,
                            fontWeight:
                                isUnread ? FontWeight.w500 : FontWeight.w400,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (unreadCount > 0) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: isMuted
                                ? context.textTertiary.withAlpha(60)
                                : NexusColors.brand,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            unreadCount > 99 ? '99+' : '$unreadCount',
                            style: NexusTypography.labelSmall.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _lastMessagePreview(Event? event) {
    if (event == null) return 'Нет сообщений';

    switch (event.type) {
      case EventTypes.Message:
        final msgType = event.messageType;
        final sender = event.senderFromMemoryOrFallback.calcDisplayname();
        final prefix = room.isDirectChat ? '' : '$sender: ';
        return switch (msgType) {
          MessageTypes.Text => '$prefix${event.plaintextBody}',
          MessageTypes.Image => '${prefix}📷 Фото',
          MessageTypes.Video => '${prefix}🎬 Видео',
          MessageTypes.Audio => '${prefix}🎵 Аудио',
          MessageTypes.File => '${prefix}📎 Файл',
          MessageTypes.Location => '${prefix}📍 Место',
          MessageTypes.Sticker => '${prefix}🎨 Стикер',
          _ => '${prefix}${event.plaintextBody}',
        };
      case EventTypes.Encrypted:
        return '🔒 Зашифрованное сообщение';
      case EventTypes.Sticker:
        return '🎨 Стикер';
      case EventTypes.RoomMember:
        return '👤 Обновление участника';
      case EventTypes.RoomCreate:
        return 'Комната создана';
      default:
        return event.plaintextBody;
    }
  }

  void _showRoomContextMenu(BuildContext context, Room room) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 8),
              ListTile(
                leading: const Icon(Icons.push_pin_rounded),
                title: const Text('Закрепить чат'),
                onTap: () => Navigator.pop(ctx),
              ),
              ListTile(
                leading: Icon(
                  room.pushRuleState == PushRuleState.notify
                      ? Icons.volume_off_rounded
                      : Icons.volume_up_rounded,
                ),
                title: Text(
                  room.pushRuleState == PushRuleState.notify
                      ? 'Заглушить уведомления'
                      : 'Включить уведомления',
                ),
                onTap: () {
                  room.setPushRuleState(
                    room.pushRuleState == PushRuleState.notify
                        ? PushRuleState.mentionsOnly
                        : PushRuleState.notify,
                  );
                  Navigator.pop(ctx);
                },
              ),
              ListTile(
                leading: const Icon(Icons.mark_chat_read_rounded),
                title: const Text('Прочитано'),
                onTap: () {
                  room.setReadMarker(room.lastEvent!.eventId);
                  Navigator.pop(ctx);
                },
              ),
              ListTile(
                leading: const Icon(Icons.archive_rounded),
                title: const Text('Архивировать'),
                onTap: () => Navigator.pop(ctx),
              ),
              const Divider(),
              ListTile(
                leading:
                    const Icon(Icons.exit_to_app_rounded, color: NexusColors.error),
                title: const Text('Покинуть чат',
                    style: TextStyle(color: NexusColors.error)),
                onTap: () {
                  Navigator.pop(ctx);
                  _confirmLeave(context, room);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _confirmLeave(BuildContext context, Room room) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Покинуть чат?'),
        content: Text('Вы уверены, что хотите покинуть "${room.getLocalizedDisplayname()}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () {
              room.leave();
              Navigator.pop(ctx);
            },
            child: const Text('Покинуть', style: TextStyle(color: NexusColors.error)),
          ),
        ],
      ),
    );
  }
}
