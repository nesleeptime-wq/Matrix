import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:matrix/matrix.dart' as matrix_sdk;
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/extensions/build_context_ext.dart';
import '../../../core/widgets/nexus_avatar.dart';
import '../../../providers/providers.dart';

class RoomInfoScreen extends ConsumerStatefulWidget {
  final String roomId;

  const RoomInfoScreen({super.key, required this.roomId});

  @override
  ConsumerState<RoomInfoScreen> createState() => _RoomInfoScreenState();
}

class _RoomInfoScreenState extends ConsumerState<RoomInfoScreen> {
  bool _showAllMembers = false;

  @override
  Widget build(BuildContext context) {
    final matrix = ref.read(matrixServiceProvider);
    final room = matrix.getRoom(widget.roomId);

    if (room == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Комната не найдена')),
      );
    }

    final members = room.getParticipants();
    final isGroup = !room.isDirectChat;
    final isEncrypted = room.encrypted;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Header
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      NexusColors.brand.withAlpha(60),
                      context.isDark
                          ? NexusColors.darkBg
                          : NexusColors.lightBg,
                    ],
                  ),
                ),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(height: 48),
                      NexusAvatar(
                        uri: room.avatar
                            ?.getThumbnail(matrix.client,
                                width: 96, height: 96)
                            .toString(),
                        name: room.getLocalizedDisplayname(),
                        size: 80,
                      ),
                      const SizedBox(height: 12),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 32),
                        child: Text(
                          room.getLocalizedDisplayname(),
                          style: NexusTypography.headlineSmall.copyWith(
                            color: context.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),

                  // Quick actions
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _QuickAction(
                        icon: Icons.search_rounded,
                        label: 'Поиск',
                        onTap: () => context.push('/search'),
                      ),
                      const SizedBox(width: 20),
                      _QuickAction(
                        icon: Icons.notifications_rounded,
                        label: room.pushRuleState ==
                                matrix_sdk.PushRuleState.dontNotify
                            ? 'Вкл. звук'
                            : 'Заглушить',
                        onTap: () async {
                          try {
                            await room.setPushRuleState(
                              room.pushRuleState ==
                                      matrix_sdk.PushRuleState.dontNotify
                                  ? matrix_sdk.PushRuleState.notify
                                  : matrix_sdk.PushRuleState.dontNotify,
                            );
                            setState(() {});
                          } catch (e) {
                            if (mounted) {
                              context.showSnackBar('Не удалось изменить звук',
                                  isError: true);
                            }
                          }
                        },
                      ),
                      const SizedBox(width: 20),
                      _QuickAction(
                        icon: Icons.push_pin_rounded,
                        label: 'Закрепить',
                        onTap: () {
                          context.showSnackBar('Закрепление скоро будет доступно');
                        },
                      ),
                      if (isGroup) ...[
                        const SizedBox(width: 20),
                        _QuickAction(
                          icon: Icons.person_add_rounded,
                          label: 'Пригласить',
                          onTap: () => _showInviteDialog(context, room),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Topic
                  if (room.topic.isNotEmpty) ...[
                    _SectionHeader('Тема'),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: context.cardColor,
                        borderRadius: BorderRadius.circular(14),
                        border:
                            Border.all(color: context.borderColor, width: 0.5),
                      ),
                      child: Text(
                        room.topic,
                        style: NexusTypography.bodyMedium.copyWith(
                          color: context.textSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Info
                  _SectionHeader('Инфо'),
                  Container(
                    decoration: BoxDecoration(
                      color: context.cardColor,
                      borderRadius: BorderRadius.circular(14),
                      border:
                          Border.all(color: context.borderColor, width: 0.5),
                    ),
                    child: Column(
                      children: [
                        ListTile(
                          leading: Icon(Icons.tag_rounded,
                              color: context.textTertiary, size: 20),
                          title: const Text('ID комнаты'),
                          subtitle: SelectableText(
                            widget.roomId,
                            style: NexusTypography.bodySmall
                                .copyWith(color: context.textTertiary),
                          ),
                          dense: true,
                        ),
                        Divider(
                            height: 0.5,
                            indent: 16,
                            color: context.dividerColor),
                        ListTile(
                          leading: Icon(
                            isEncrypted
                                ? Icons.lock_rounded
                                : Icons.lock_open_rounded,
                            color: isEncrypted
                                ? NexusColors.success
                                : context.textTertiary,
                            size: 20,
                          ),
                          title: Text(
                            isEncrypted ? 'Зашифровано' : 'Не зашифровано',
                          ),
                          subtitle: Text(
                            isEncrypted
                                ? 'Сообщения защищены сквозным шифрованием'
                                : 'Нажмите, чтобы включить шифрование',
                            style: NexusTypography.bodySmall
                                .copyWith(color: context.textTertiary),
                          ),
                          trailing: !isEncrypted
                              ? const Icon(Icons.chevron_right_rounded, size: 20)
                              : null,
                          onTap: !isEncrypted
                              ? () => _enableEncryption(context, room)
                              : null,
                          dense: true,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Members
                  _SectionHeader(
                      'Участники (${room.summary.mJoinedMemberCount ?? members.length})'),
                  Container(
                    decoration: BoxDecoration(
                      color: context.cardColor,
                      borderRadius: BorderRadius.circular(14),
                      border:
                          Border.all(color: context.borderColor, width: 0.5),
                    ),
                    child: Column(
                      children: [
                        ...members
                            .take(_showAllMembers ? members.length : 5)
                            .map((member) {
                          final powerLevel = room.getPowerLevelByUserId(member.id);
                          String? role;
                          if (powerLevel >= 100) {
                            role = 'Админ';
                          } else if (powerLevel >= 50) {
                            role = 'Модератор';
                          }

                          return ListTile(
                            leading: NexusAvatar(
                              uri: member.avatarUrl
                                  ?.getThumbnail(matrix.client,
                                      width: 40, height: 40)
                                  .toString(),
                              name: member.displayName ?? member.id,
                              size: 38,
                            ),
                            title: Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    member.displayName ?? member.id,
                                    style: NexusTypography.bodyMedium,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                if (role != null) ...[
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 6, vertical: 1),
                                    decoration: BoxDecoration(
                                      color: NexusColors.brand.withAlpha(20),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      role,
                                      style:
                                          NexusTypography.labelSmall.copyWith(
                                        color: NexusColors.brand,
                                        fontSize: 10,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            subtitle: Text(
                              member.id,
                              style: NexusTypography.bodySmall.copyWith(
                                color: context.textTertiary,
                                fontSize: 11,
                              ),
                            ),
                            onTap: () => context.push('/user/${member.id}'),
                            dense: true,
                          );
                        }),
                        if (members.length > 5 && !_showAllMembers)
                          TextButton(
                            onPressed: () =>
                                setState(() => _showAllMembers = true),
                            child: Text('Показать всех (${members.length})'),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Leave room
                  Center(
                    child: TextButton.icon(
                      onPressed: () => _confirmLeave(context, room),
                      icon: const Icon(Icons.exit_to_app_rounded,
                          color: NexusColors.error, size: 20),
                      label: Text(
                        'Покинуть комнату',
                        style: NexusTypography.labelLarge
                            .copyWith(color: NexusColors.error),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _enableEncryption(BuildContext context, matrix_sdk.Room room) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Включить шифрование?'),
        content: const Text(
          'После включения шифрования его нельзя будет отключить. '
          'Все новые сообщения будут защищены сквозным шифрованием.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                await room.enableEncryption();
                if (mounted) {
                  setState(() {});
                  context.showSnackBar('Шифрование включено');
                }
              } catch (e) {
                if (mounted) {
                  final msg = e.toString();
                  if (msg.contains('M_FORBIDDEN')) {
                    context.showSnackBar('Недостаточно прав для включения шифрования', isError: true);
                  } else {
                    context.showSnackBar('Не удалось включить шифрование: $msg', isError: true);
                  }
                }
              }
            },
            child: const Text('Включить'),
          ),
        ],
      ),
    );
  }

  void _showInviteDialog(BuildContext context, matrix_sdk.Room room) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Пригласить пользователя'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: '@user:matrix.org',
            labelText: 'Matrix ID',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final userId = controller.text.trim();
              if (userId.isEmpty) return;
              try {
                await room.invite(userId);
                if (mounted) {
                  context.showSnackBar('Приглашение отправлено $userId');
                }
              } catch (e) {
                if (mounted) {
                  context.showSnackBar('Не удалось пригласить', isError: true);
                }
              }
            },
            child: const Text('Пригласить'),
          ),
        ],
      ),
    );
  }

  void _confirmLeave(BuildContext context, matrix_sdk.Room room) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Покинуть комнату?'),
        content: Text(
            'Вы уверены, что хотите покинуть "${room.getLocalizedDisplayname()}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                await room.leave();
                if (mounted) {
                  context.go('/');
                }
              } catch (e) {
                if (mounted) {
                  context.showSnackBar('Не удалось покинуть комнату', isError: true);
                }
              }
            },
            child: const Text('Покинуть',
                style: TextStyle(color: NexusColors.error)),
          ),
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Column(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: NexusColors.brand.withAlpha(20),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: NexusColors.brand, size: 22),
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
