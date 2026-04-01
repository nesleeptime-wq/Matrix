import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:matrix/matrix.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/extensions/build_context_ext.dart';
import '../../../core/extensions/datetime_ext.dart';
import '../../../core/widgets/nexus_loading.dart';
import '../../../core/widgets/nexus_error_state.dart';
import '../../../providers/providers.dart';
import '../widgets/message_bubble.dart';
import '../widgets/message_input.dart';
import '../widgets/chat_app_bar.dart';
import '../widgets/date_separator.dart';

class ChatScreen extends ConsumerStatefulWidget {
  final String roomId;
  const ChatScreen({super.key, required this.roomId});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  Timeline? _timeline;
  bool _isLoading = true;
  bool _isLoadingMore = false;
  String? _error;
  Event? _replyTo;
  Event? _editEvent;
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _loadTimeline();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _timeline?.cancelSubscriptions();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 200 &&
        !_isLoadingMore) {
      _loadMore();
    }
  }

  Future<void> _loadTimeline() async {
    try {
      final matrix = ref.read(matrixServiceProvider);
      final room = matrix.getRoom(widget.roomId);
      if (room == null) {
        setState(() {
          _error = 'Комната не найдена';
          _isLoading = false;
        });
        return;
      }

      _timeline = await room.getTimeline(
        onUpdate: () {
          if (mounted) setState(() {});
        },
      );

      // Mark as read
      if (room.notificationCount > 0 || room.isUnreadOrInvited) {
        room.setReadMarker(
          room.lastEvent?.eventId ?? '',
          mRead: room.lastEvent?.eventId ?? '',
        );
      }

      setState(() => _isLoading = false);
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Не удалось загрузить сообщения';
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _loadMore() async {
    if (_timeline == null || !_timeline!.canRequestHistory) return;
    setState(() => _isLoadingMore = true);
    try {
      await _timeline!.requestHistory(historyCount: 50);
    } catch (_) {}
    if (mounted) setState(() => _isLoadingMore = false);
  }

  @override
  Widget build(BuildContext context) {
    final matrix = ref.read(matrixServiceProvider);
    final room = matrix.getRoom(widget.roomId);

    if (room == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const NexusErrorState(title: 'Комната не найдена'),
      );
    }

    return Scaffold(
      appBar: ChatAppBar(room: room),
      body: Column(
        children: [
          // Messages
          Expanded(
            child: _buildMessageList(room),
          ),
          // Reply preview
          if (_replyTo != null)
            _ReplyPreviewBar(
              event: _replyTo!,
              onCancel: () => setState(() => _replyTo = null),
            ),
          if (_editEvent != null)
            _EditPreviewBar(
              event: _editEvent!,
              onCancel: () => setState(() => _editEvent = null),
            ),
          // Input
          MessageInput(
            room: room,
            replyTo: _replyTo,
            editEvent: _editEvent,
            onSent: () {
              setState(() {
                _replyTo = null;
                _editEvent = null;
              });
              if (_scrollController.hasClients) {
                _scrollController.animateTo(
                  0,
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeOut,
                );
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMessageList(Room room) {
    if (_isLoading) {
      return const NexusLoading(message: 'Загрузка сообщений...');
    }
    if (_error != null) {
      return NexusErrorState(
        message: _error,
        onRetry: () {
          setState(() {
            _isLoading = true;
            _error = null;
          });
          _loadTimeline();
        },
      );
    }

    final events = _timeline?.events
            .where((e) =>
                e.type == EventTypes.Message ||
                e.type == EventTypes.Encrypted ||
                e.type == EventTypes.Sticker)
            .toList() ??
        [];

    if (events.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.chat_bubble_outline_rounded,
                size: 48, color: context.textTertiary.withAlpha(80)),
            const SizedBox(height: 16),
            Text(
              'Нет сообщений',
              style: NexusTypography.bodyLarge.copyWith(
                color: context.textTertiary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Напишите первое сообщение!',
              style: NexusTypography.bodySmall.copyWith(
                color: context.textTertiary.withAlpha(150),
              ),
            ),
          ],
        ),
      );
    }

    final myUserId = ref.read(matrixServiceProvider).userId;

    return ListView.builder(
      controller: _scrollController,
      reverse: true,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      itemCount: events.length + (_isLoadingMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (_isLoadingMore && index == events.length) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: NexusLoading(size: 24),
          );
        }

        final event = events[index];
        final prevEvent = index < events.length - 1 ? events[index + 1] : null;
        final nextEvent = index > 0 ? events[index - 1] : null;

        final showDateSeparator = prevEvent == null ||
            !event.originServerTs.isSameDay(prevEvent.originServerTs);

        final isOwn = event.senderId == myUserId;
        final showSender = !isOwn &&
            !room.isDirectChat &&
            (nextEvent == null || nextEvent.senderId != event.senderId);
        final isFirstInGroup =
            prevEvent == null || prevEvent.senderId != event.senderId;
        final isLastInGroup =
            nextEvent == null || nextEvent.senderId != event.senderId;

        return Column(
          children: [
            if (showDateSeparator)
              DateSeparator(date: event.originServerTs),
            MessageBubble(
              event: event,
              isOwn: isOwn,
              showSender: showSender,
              isFirstInGroup: isFirstInGroup,
              isLastInGroup: isLastInGroup,
              timeline: _timeline!,
              onReply: () => setState(() => _replyTo = event),
              onEdit: isOwn ? () => setState(() => _editEvent = event) : null,
            ),
          ],
        );
      },
    );
  }
}

class _ReplyPreviewBar extends StatelessWidget {
  final Event event;
  final VoidCallback onCancel;

  const _ReplyPreviewBar({required this.event, required this.onCancel});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: context.surfaceColor,
        border: Border(
          top: BorderSide(color: context.dividerColor, width: 0.5),
        ),
      ),
      child: Row(
        children: [
          Icon(Icons.reply_rounded, size: 20, color: NexusColors.brand),
          const SizedBox(width: 8),
          Container(
            width: 3,
            height: 36,
            decoration: BoxDecoration(
              color: NexusColors.brand,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  event.senderFromMemoryOrFallback.calcDisplayname(),
                  style: NexusTypography.labelSmall.copyWith(
                    color: NexusColors.brand,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _previewText(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: NexusTypography.bodySmall
                      .copyWith(color: context.textSecondary),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onCancel,
            icon: const Icon(Icons.close_rounded, size: 18),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
          ),
        ],
      ),
    );
  }

  String _previewText() {
    switch (event.messageType) {
      case MessageTypes.Image:
        return '📷 Фото';
      case MessageTypes.Video:
        return '🎬 Видео';
      case MessageTypes.Audio:
        return '🎵 Аудио';
      case MessageTypes.File:
        return '📎 Файл';
      case MessageTypes.Location:
        return '📍 Местоположение';
      default:
        return event.plaintextBody;
    }
  }
}

class _EditPreviewBar extends StatelessWidget {
  final Event event;
  final VoidCallback onCancel;

  const _EditPreviewBar({required this.event, required this.onCancel});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: context.surfaceColor,
        border: Border(
          top: BorderSide(color: context.dividerColor, width: 0.5),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 3,
            height: 36,
            decoration: BoxDecoration(
              color: NexusColors.warning,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Редактирование сообщения',
                  style: NexusTypography.labelSmall
                      .copyWith(color: NexusColors.warning),
                ),
                Text(
                  event.plaintextBody,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: NexusTypography.bodySmall
                      .copyWith(color: context.textSecondary),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onCancel,
            icon: const Icon(Icons.close_rounded, size: 18),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
          ),
        ],
      ),
    );
  }
}
