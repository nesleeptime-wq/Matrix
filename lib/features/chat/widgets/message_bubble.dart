import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:matrix/matrix.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/extensions/build_context_ext.dart';
import '../../../core/extensions/datetime_ext.dart';
import '../../../core/widgets/nexus_avatar.dart';
import '../../../providers/providers.dart';
import '../../../services/matrix_service.dart';
import 'reactions_row.dart';
import 'message_status_icon.dart';

class MessageBubble extends ConsumerStatefulWidget {
  final Event event;
  final bool isOwn;
  final bool showSender;
  final bool isFirstInGroup;
  final bool isLastInGroup;
  final Timeline timeline;
  final VoidCallback? onReply;
  final VoidCallback? onEdit;

  const MessageBubble({
    super.key,
    required this.event,
    required this.isOwn,
    required this.showSender,
    required this.isFirstInGroup,
    required this.isLastInGroup,
    required this.timeline,
    this.onReply,
    this.onEdit,
  });

  @override
  ConsumerState<MessageBubble> createState() => _MessageBubbleState();
}

class _MessageBubbleState extends ConsumerState<MessageBubble> with SingleTickerProviderStateMixin {
  double _dragOffset = 0;
  bool _didTrigger = false;
  late AnimationController _resetController;
  late Animation<double> _resetAnimation;

  @override
  void initState() {
    super.initState();
    _resetController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
    _resetAnimation = Tween<double>(begin: 0, end: 0).animate(
      CurvedAnimation(parent: _resetController, curve: Curves.easeOutCubic),
    );
    _resetController.addListener(() {
      setState(() {
        _dragOffset = _resetAnimation.value;
      });
    });
  }

  @override
  void dispose() {
    _resetController.dispose();
    super.dispose();
  }

  void _onHorizontalDragUpdate(DragUpdateDetails details) {
    setState(() {
      if (widget.isOwn) {
        _dragOffset = (_dragOffset + details.delta.dx).clamp(-80.0, 0.0);
      } else {
        _dragOffset = (_dragOffset + details.delta.dx).clamp(0.0, 80.0);
      }
    });
    // Trigger reply at 60px threshold
    if (_dragOffset.abs() >= 60 && !_didTrigger) {
      _didTrigger = true;
      HapticFeedback.lightImpact();
    }
  }

  void _onHorizontalDragEnd(DragEndDetails details) {
    if (_didTrigger) {
      widget.onReply?.call();
    }
    _didTrigger = false;
    _resetAnimation = Tween<double>(begin: _dragOffset, end: 0.0).animate(
      CurvedAnimation(parent: _resetController, curve: Curves.easeOutCubic),
    );
    _resetController.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final event = widget.event;
    final isOwn = widget.isOwn;
    final matrix = ref.read(matrixServiceProvider);
    final isEdited = event.hasAggregatedEvents(
      widget.timeline,
      RelationshipTypes.edit,
    );

    final replyIconOpacity = (_dragOffset.abs() / 60).clamp(0.0, 1.0);

    return GestureDetector(
      onLongPress: () => _showActions(context),
      onHorizontalDragUpdate: _onHorizontalDragUpdate,
      onHorizontalDragEnd: _onHorizontalDragEnd,
      child: Stack(
        alignment: isOwn ? Alignment.centerRight : Alignment.centerLeft,
        children: [
          // Reply icon behind the bubble
          Positioned(
            left: isOwn ? null : 8,
            right: isOwn ? 8 : null,
            child: Opacity(
              opacity: replyIconOpacity,
              child: Container(
                width: 32, height: 32,
                decoration: BoxDecoration(
                  color: NexusColors.brand.withAlpha(30),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(Icons.reply_rounded, color: NexusColors.brand, size: 16),
              ),
            ),
          ),
          // Actual bubble with translate
          Transform.translate(
            offset: Offset(_dragOffset, 0),
            child: Padding(
              padding: EdgeInsets.only(
                left: isOwn ? 56 : 8,
                right: isOwn ? 8 : 56,
                top: widget.isFirstInGroup ? 6 : 1,
                bottom: widget.isLastInGroup ? 2 : 1,
              ),
              child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment:
                isOwn ? MainAxisAlignment.end : MainAxisAlignment.start,
            children: [
              // Avatar for other users
              if (!isOwn && widget.isLastInGroup)
                Padding(
                  padding: const EdgeInsets.only(right: 6, bottom: 2),
                  child: NexusAvatar(
                    uri: event.senderFromMemoryOrFallback.avatarUrl != null
                        ? matrix
                            .thumbnailUri(
                                event.senderFromMemoryOrFallback.avatarUrl!,
                                width: 64,
                                height: 64)
                            ?.toString()
                        : null,
                    name: event.senderFromMemoryOrFallback.calcDisplayname(),
                    size: 28,
                    onTap: () => context.push('/user/${event.senderId}'),
                  ),
                )
              else if (!isOwn)
                const SizedBox(width: 34),

              // Bubble
              Flexible(
                child: Column(
                  crossAxisAlignment:
                      isOwn ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 9),
                      decoration: BoxDecoration(
                        color: isOwn ? context.ownBubble : context.otherBubble,
                        borderRadius: _bubbleRadius(),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Sender name
                          if (widget.showSender && !isOwn) ...[
                            Text(
                              event.senderFromMemoryOrFallback.calcDisplayname(),
                              style: NexusTypography.messageSender.copyWith(
                                color: _senderColor(event.senderId),
                              ),
                            ),
                            const SizedBox(height: 2),
                          ],

                          // Reply
                          if ((event.content['m.relates_to'] as Map?)?['m.in_reply_to'] != null) ...[
                            _ReplyQuote(
                              event: event,
                              timeline: widget.timeline,
                              isDark: context.isDark,
                            ),
                            const SizedBox(height: 4),
                          ],

                          // Content
                          _buildContent(context, matrix, event),

                          // Timestamp row
                          const SizedBox(height: 3),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (isEdited) ...[
                                Text(
                                  'изм.',
                                  style: NexusTypography.messageTimestamp.copyWith(
                                    color: context.textTertiary.withAlpha(150),
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                                const SizedBox(width: 4),
                              ],
                              Text(
                                event.originServerTs.timeOnly,
                                style: NexusTypography.messageTimestamp.copyWith(
                                  color: context.textTertiary.withAlpha(180),
                                ),
                              ),
                              if (isOwn) ...[
                                const SizedBox(width: 4),
                                MessageStatusIcon(status: event.status),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),

                    // Reactions
                    if (event.hasAggregatedEvents(
                        widget.timeline, RelationshipTypes.reaction))
                      ReactionsRow(event: event, timeline: widget.timeline),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context, MatrixService matrix, Event event) {
    switch (event.messageType) {
      case MessageTypes.Text:
      case MessageTypes.Notice:
      case MessageTypes.Emote:
        final text = event.messageType == MessageTypes.Emote
            ? '* ${event.senderFromMemoryOrFallback.calcDisplayname()} ${event.plaintextBody}'
            : event.plaintextBody;

        // Check if message is emoji-only (1-3 emojis)
        final emojiOnly = RegExp(r'^[\p{Emoji_Presentation}\p{Extended_Pictographic}\s]{1,10}$', unicode: true)
            .hasMatch(text.trim()) && text.trim().runes.length <= 10;

        if (emojiOnly) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Text(
              text.trim(),
              style: const TextStyle(fontSize: 42),
            ),
          );
        }

        // Try HTML rendering if formatted body exists
        final formattedBody = event.formattedText;
        if (formattedBody.isNotEmpty && formattedBody != event.plaintextBody) {
          return Html(
            data: formattedBody,
            style: {
              'body': Style(
                margin: Margins.zero,
                padding: HtmlPaddings.zero,
                fontSize: FontSize(15),
                color: context.textPrimary,
                lineHeight: const LineHeight(1.35),
              ),
              'a': Style(color: NexusColors.brand),
              'code': Style(
                backgroundColor: context.isDark
                    ? Colors.white.withAlpha(15)
                    : Colors.black.withAlpha(15),
                padding: HtmlPaddings.symmetric(horizontal: 4, vertical: 2),
                fontFamily: 'monospace',
                fontSize: FontSize(13),
              ),
              'pre': Style(
                backgroundColor: context.isDark
                    ? Colors.white.withAlpha(10)
                    : Colors.black.withAlpha(10),
                padding: HtmlPaddings.all(10),
              ),
              'blockquote': Style(
                border: const Border(left: BorderSide(color: NexusColors.brand, width: 3)),
                padding: HtmlPaddings.only(left: 10),
                margin: Margins.only(left: 0),
              ),
            },
            onLinkTap: (url, _, __) {
              if (url != null) launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
            },
          );
        }

        return SelectableText(
          text,
          style: NexusTypography.messageBody.copyWith(
            color: context.textPrimary,
          ),
        );
      case MessageTypes.Image:
        return _ImageContent(event: event, matrix: matrix);
      case MessageTypes.Video:
        return _MediaPlaceholder(
          icon: Icons.play_circle_filled_rounded,
          label: event.body,
          onTap: () {
            final url = matrix.contentUri(event.attachmentMxcUrl)?.toString();
            if (url != null) {
              context.push('/media', extra: {'url': url, 'title': event.body});
            }
          },
        );
      case MessageTypes.Audio:
        return _MediaPlaceholder(
          icon: Icons.audiotrack_rounded,
          label: event.body,
          onTap: () {},
        );
      case MessageTypes.File:
        return _MediaPlaceholder(
          icon: Icons.insert_drive_file_rounded,
          label: event.body,
          onTap: () {},
        );
      case MessageTypes.Location:
        return _MediaPlaceholder(
          icon: Icons.location_on_rounded,
          label: 'Местоположение',
          onTap: () {},
        );
      default:
        if (event.type == EventTypes.Encrypted) {
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.lock_rounded,
                  size: 14, color: context.textTertiary),
              const SizedBox(width: 6),
              Text(
                'Зашифрованное сообщение',
                style: NexusTypography.messageBody.copyWith(
                  color: context.textTertiary,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          );
        }
        return Text(
          event.plaintextBody,
          style:
              NexusTypography.messageBody.copyWith(color: context.textPrimary),
        );
    }
  }

  BorderRadius _bubbleRadius() {
    const r = Radius.circular(18);
    const rSmall = Radius.circular(4);

    if (widget.isOwn) {
      return BorderRadius.only(
        topLeft: r,
        topRight: widget.isFirstInGroup ? r : rSmall,
        bottomLeft: r,
        bottomRight: widget.isLastInGroup ? r : rSmall,
      );
    }
    return BorderRadius.only(
      topLeft: widget.isFirstInGroup ? r : rSmall,
      topRight: r,
      bottomLeft: widget.isLastInGroup ? r : rSmall,
      bottomRight: r,
    );
  }

  Color _senderColor(String id) {
    final hash = id.hashCode.abs();
    const colors = [
      Color(0xFF6C5CE7),
      Color(0xFF00D2FF),
      Color(0xFFFF6B9D),
      Color(0xFF00E676),
      Color(0xFFFFA726),
      Color(0xFFAB47BC),
      Color(0xFF26C6DA),
      Color(0xFFEF5350),
      Color(0xFF66BB6A),
      Color(0xFF5C6BC0),
    ];
    return colors[hash % colors.length];
  }

  void _showActions(BuildContext context) {
    HapticFeedback.mediumImpact();
    showModalBottomSheet(
      context: context,
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 8),
              if (widget.onReply != null)
                ListTile(
                  leading: const Icon(Icons.reply_rounded),
                  title: const Text('Ответить'),
                  onTap: () {
                    Navigator.pop(ctx);
                    widget.onReply!();
                  },
                ),
              if (widget.onEdit != null)
                ListTile(
                  leading: const Icon(Icons.edit_rounded),
                  title: const Text('Редактировать'),
                  onTap: () {
                    Navigator.pop(ctx);
                    widget.onEdit!();
                  },
                ),
              ListTile(
                leading: const Icon(Icons.content_copy_rounded),
                title: const Text('Копировать'),
                onTap: () {
                  Clipboard.setData(
                      ClipboardData(text: widget.event.plaintextBody));
                  Navigator.pop(ctx);
                  context.showNexusSnackBar('Скопировано');
                },
              ),
              ListTile(
                leading: const Icon(Icons.forward_rounded),
                title: const Text('Переслать'),
                onTap: () {
                  Navigator.pop(ctx);
                  _showForwardDialog(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.push_pin_rounded),
                title: const Text('Закрепить'),
                onTap: () {
                  Navigator.pop(ctx);
                  _pinMessage(context);
                },
              ),
              // Reactions quick-pick
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: ['👍', '❤️', '😂', '😮', '😢', '🎉']
                      .map((emoji) => GestureDetector(
                            onTap: () {
                              widget.event.room.sendReaction(widget.event.eventId, emoji);
                              Navigator.pop(ctx);
                            },
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: context.surfaceColor,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(emoji, style: const TextStyle(fontSize: 24)),
                            ),
                          ))
                      .toList(),
                ),
              ),
              if (widget.isOwn) ...[
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.delete_outline_rounded,
                      color: NexusColors.error),
                  title: const Text('Удалить',
                      style: TextStyle(color: NexusColors.error)),
                  onTap: () {
                    Navigator.pop(ctx);
                    _confirmDelete(context);
                  },
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  void _showForwardDialog(BuildContext context) {
    final rooms = widget.event.room.client.rooms
        .where((r) => !r.isSpace && r.id != widget.event.room.id)
        .toList()
      ..sort((a, b) {
        final aT = a.lastEvent?.originServerTs ?? DateTime(1970);
        final bT = b.lastEvent?.originServerTs ?? DateTime(1970);
        return bT.compareTo(aT);
      });

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.6,
          minChildSize: 0.3,
          maxChildSize: 0.85,
          expand: false,
          builder: (_, scrollController) {
            return Column(
              children: [
                const SizedBox(height: 12),
                Container(
                  width: 40, height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.withAlpha(80),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text('Переслать в...', style: NexusTypography.titleMedium),
                ),
                Expanded(
                  child: ListView.builder(
                    controller: scrollController,
                    itemCount: rooms.length,
                    itemBuilder: (_, i) {
                      final room = rooms[i];
                      return ListTile(
                        title: Text(room.getLocalizedDisplayname(), maxLines: 1, overflow: TextOverflow.ellipsis),
                        onTap: () async {
                          Navigator.pop(ctx);
                          try {
                            await room.sendTextEvent(widget.event.plaintextBody);
                            if (context.mounted) {
                              context.showNexusSnackBar('Пересланo в ${room.getLocalizedDisplayname()}');
                            }
                          } catch (e) {
                            if (context.mounted) {
                              context.showNexusSnackBar('Не удалось переслать', isError: true);
                            }
                          }
                        },
                      );
                    },
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _pinMessage(BuildContext context) async {
    try {
      // Get current pinned events
      final pinnedIds = List<String>.from(
        widget.event.room.getState(EventTypes.RoomPinnedEvents)?.content['pinned'] as List? ?? [],
      );
      final wasPinned = pinnedIds.contains(widget.event.eventId);
      if (wasPinned) {
        pinnedIds.remove(widget.event.eventId);
      } else {
        pinnedIds.add(widget.event.eventId);
      }
      await widget.event.room.client.setRoomStateWithKey(
        widget.event.room.id,
        EventTypes.RoomPinnedEvents,
        '',
        {'pinned': pinnedIds},
      );
      if (context.mounted) {
        context.showNexusSnackBar(
          wasPinned ? 'Сообщение откреплено' : 'Сообщение закреплено',
        );
      }
    } catch (e) {
      if (context.mounted) {
        final msg = e.toString();
        if (msg.contains('M_FORBIDDEN')) {
          context.showNexusSnackBar('Недостаточно прав для закрепления', isError: true);
        } else {
          context.showNexusSnackBar('Не удалось закрепить: $msg', isError: true);
        }
      }
    }
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Удалить сообщение?'),
        content: const Text('Это действие нельзя отменить.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () {
              widget.event.room.redactEvent(widget.event.eventId);
              Navigator.pop(ctx);
            },
            child: const Text('Удалить',
                style: TextStyle(color: NexusColors.error)),
          ),
        ],
      ),
    );
  }
}

class _ImageContent extends StatelessWidget {
  final Event event;
  final MatrixService matrix;

  const _ImageContent({required this.event, required this.matrix});

  @override
  Widget build(BuildContext context) {
    final thumbUrl =
        matrix.thumbnailUri(event.attachmentMxcUrl, width: 400, height: 400)?.toString();

    return GestureDetector(
      onTap: () {
        final url = matrix.contentUri(event.attachmentMxcUrl)?.toString();
        if (url != null) {
          context.push('/media', extra: {'url': url, 'title': event.body});
        }
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 280, maxHeight: 300),
          child: thumbUrl != null
              ? Image.network(
                  thumbUrl,
                  fit: BoxFit.cover,
                  loadingBuilder: (_, child, progress) {
                    if (progress == null) return child;
                    return Container(
                      width: 200,
                      height: 150,
                      color: context.surfaceColor,
                      child: Center(
                        child: CircularProgressIndicator(
                          value: progress.expectedTotalBytes != null
                              ? progress.cumulativeBytesLoaded /
                                  progress.expectedTotalBytes!
                              : null,
                          strokeWidth: 2,
                          color: NexusColors.brand,
                        ),
                      ),
                    );
                  },
                  errorBuilder: (_, __, ___) => Container(
                    width: 200,
                    height: 100,
                    color: context.surfaceColor,
                    child: const Icon(Icons.broken_image_rounded),
                  ),
                )
              : Container(
                  width: 200,
                  height: 100,
                  color: context.surfaceColor,
                  child: const Icon(Icons.image_rounded),
                ),
        ),
      ),
    );
  }
}

class _MediaPlaceholder extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _MediaPlaceholder({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: NexusColors.brand.withAlpha(15),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 22, color: NexusColors.brand),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label,
                style: NexusTypography.bodyMedium.copyWith(
                  color: NexusColors.brand,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReplyQuote extends StatelessWidget {
  final Event event;
  final Timeline timeline;
  final bool isDark;

  const _ReplyQuote({
    required this.event,
    required this.timeline,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Event?>(
      future: event.getReplyEvent(timeline),
      builder: (context, snapshot) {
        final replyEvent = snapshot.data;

        return Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: isDark
                ? Colors.white.withAlpha(8)
                : Colors.black.withAlpha(8),
            borderRadius: BorderRadius.circular(8),
            border: Border(
              left: BorderSide(
                color: NexusColors.brand.withAlpha(150),
                width: 3,
              ),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                replyEvent?.senderFromMemoryOrFallback.calcDisplayname() ?? 'Неизвестный',
                style: NexusTypography.labelSmall.copyWith(
                  color: NexusColors.brand,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                replyEvent?.plaintextBody ?? '...',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: NexusTypography.bodySmall.copyWith(
                  color: context.textSecondary,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
