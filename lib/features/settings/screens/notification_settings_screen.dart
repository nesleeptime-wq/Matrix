import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/extensions/build_context_ext.dart';

class NotificationSettingsScreen extends ConsumerStatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  ConsumerState<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends ConsumerState<NotificationSettingsScreen> {
  bool _enableNotifications = true;
  bool _soundEnabled = true;
  bool _vibrationEnabled = true;
  bool _showPreviews = true;
  bool _directMessages = true;
  bool _groupMessages = true;
  bool _mentions = true;
  bool _invites = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Уведомления'),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        children: [
          // Master toggle
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  NexusColors.brand.withAlpha(context.isDark ? 30 : 15),
                  NexusColors.accent.withAlpha(context.isDark ? 15 : 8),
                ],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                  color: NexusColors.brand.withAlpha(40), width: 0.5),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: NexusColors.brand.withAlpha(30),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.notifications_active_rounded,
                      color: NexusColors.brand, size: 24),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Push-уведомления',
                        style: NexusTypography.titleSmall.copyWith(
                          color: context.textPrimary,
                        ),
                      ),
                      Text(
                        'Получать оповещения о новых сообщениях',
                        style: NexusTypography.bodySmall.copyWith(
                          color: context.textTertiary,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: _enableNotifications,
                  onChanged: (v) => setState(() => _enableNotifications = v),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Behavior
          _SectionHeader('Поведение'),
          _ToggleTile(
            icon: Icons.volume_up_rounded,
            title: 'Звук',
            subtitle: 'Звук уведомления',
            value: _soundEnabled,
            onChanged: (v) => setState(() => _soundEnabled = v),
            enabled: _enableNotifications,
          ),
          _ToggleTile(
            icon: Icons.vibration_rounded,
            title: 'Вибрация',
            subtitle: 'Вибрировать при уведомлении',
            value: _vibrationEnabled,
            onChanged: (v) => setState(() => _vibrationEnabled = v),
            enabled: _enableNotifications,
          ),
          _ToggleTile(
            icon: Icons.visibility_rounded,
            title: 'Предпросмотр',
            subtitle: 'Показывать текст в уведомлениях',
            value: _showPreviews,
            onChanged: (v) => setState(() => _showPreviews = v),
            enabled: _enableNotifications,
          ),
          const SizedBox(height: 20),

          // Notification types
          _SectionHeader('Уведомлять о'),
          _ToggleTile(
            icon: Icons.chat_bubble_rounded,
            title: 'Личные сообщения',
            subtitle: 'Диалоги один на один',
            value: _directMessages,
            onChanged: (v) => setState(() => _directMessages = v),
            enabled: _enableNotifications,
          ),
          _ToggleTile(
            icon: Icons.group_rounded,
            title: 'Групповые сообщения',
            subtitle: 'Сообщения в групповых комнатах',
            value: _groupMessages,
            onChanged: (v) => setState(() => _groupMessages = v),
            enabled: _enableNotifications,
          ),
          _ToggleTile(
            icon: Icons.alternate_email_rounded,
            title: 'Упоминания',
            subtitle: 'Когда вас упомянули',
            value: _mentions,
            onChanged: (v) => setState(() => _mentions = v),
            enabled: _enableNotifications,
          ),
          _ToggleTile(
            icon: Icons.mail_rounded,
            title: 'Приглашения',
            subtitle: 'Приглашения в комнаты',
            value: _invites,
            onChanged: (v) => setState(() => _invites = v),
            enabled: _enableNotifications,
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
  final bool enabled;

  const _ToggleTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1.0 : 0.4,
      child: ListTile(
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
            style: NexusTypography.bodySmall
                .copyWith(color: context.textTertiary)),
        trailing: Switch(
          value: value,
          onChanged: enabled ? onChanged : null,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
      ),
    );
  }
}
