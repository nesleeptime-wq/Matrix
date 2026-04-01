import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/extensions/build_context_ext.dart';
import '../../../core/widgets/nexus_text_field.dart';
import '../../../providers/providers.dart';

class CreateRoomScreen extends ConsumerStatefulWidget {
  const CreateRoomScreen({super.key});

  @override
  ConsumerState<CreateRoomScreen> createState() => _CreateRoomScreenState();
}

class _CreateRoomScreenState extends ConsumerState<CreateRoomScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _nameController = TextEditingController();
  final _topicController = TextEditingController();
  final _inviteController = TextEditingController();
  bool _isEncrypted = true;
  bool _isPublic = false;
  bool _isCreating = false;

  // For DM
  final _dmUserController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _nameController.dispose();
    _topicController.dispose();
    _inviteController.dispose();
    _dmUserController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Новый диалог'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Личное сообщение'),
            Tab(text: 'Группа / Комната'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildDmTab(context),
          _buildGroupTab(context),
        ],
      ),
    );
  }

  Widget _buildDmTab(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Начать личный диалог',
            style: NexusTypography.titleMedium.copyWith(
              color: context.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Введите Matrix ID собеседника.',
            style: NexusTypography.bodySmall.copyWith(
              color: context.textTertiary,
            ),
          ),
          const SizedBox(height: 24),

          NexusTextField(
            controller: _dmUserController,
            labelText: 'Matrix ID',
            hintText: '@user:matrix.org',
            prefixIcon: Icons.alternate_email_rounded,
          ),
          const SizedBox(height: 24),

          SizedBox(
            width: double.infinity,
            height: 50,
            child: FilledButton(
              onPressed: _isCreating ? null : _createDm,
              child: _isCreating
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white),
                    )
                  : const Text('Начать чат'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGroupTab(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Создать группу или комнату',
            style: NexusTypography.titleMedium.copyWith(
              color: context.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Настройте комнату для команды, проекта или сообщества.',
            style: NexusTypography.bodySmall.copyWith(
              color: context.textTertiary,
            ),
          ),
          const SizedBox(height: 24),

          NexusTextField(
            controller: _nameController,
            labelText: 'Название комнаты',
            hintText: 'Моя комната',
            prefixIcon: Icons.tag_rounded,
          ),
          const SizedBox(height: 16),

          NexusTextField(
            controller: _topicController,
            labelText: 'Тема (необязательно)',
            hintText: 'О чем эта комната?',
            prefixIcon: Icons.short_text_rounded,
            maxLines: 2,
          ),
          const SizedBox(height: 20),

          // Settings
          Container(
            decoration: BoxDecoration(
              color: context.cardColor,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: context.borderColor, width: 0.5),
            ),
            child: Column(
              children: [
                SwitchListTile(
                  title: Text('Шифрование', style: NexusTypography.bodyMedium),
                  subtitle: Text(
                    'Включить сквозное шифрование',
                    style: NexusTypography.bodySmall.copyWith(
                        color: context.textTertiary),
                  ),
                  secondary: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: NexusColors.success.withAlpha(20),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.lock_rounded,
                        size: 20, color: NexusColors.success),
                  ),
                  value: _isEncrypted,
                  onChanged: (v) => setState(() => _isEncrypted = v),
                ),
                Divider(height: 0.5, indent: 56, color: context.dividerColor),
                SwitchListTile(
                  title: Text('Публичная', style: NexusTypography.bodyMedium),
                  subtitle: Text(
                    'Любой может найти и присоединиться',
                    style: NexusTypography.bodySmall.copyWith(
                        color: context.textTertiary),
                  ),
                  secondary: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: NexusColors.brand.withAlpha(20),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.public_rounded,
                        size: 20, color: NexusColors.brand),
                  ),
                  value: _isPublic,
                  onChanged: (v) => setState(() => _isPublic = v),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          SizedBox(
            width: double.infinity,
            height: 50,
            child: FilledButton(
              onPressed: _isCreating ? null : _createGroup,
              child: _isCreating
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white),
                    )
                  : const Text('Создать комнату'),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _createDm() async {
    final userId = _dmUserController.text.trim();
    if (userId.isEmpty) {
      context.showSnackBar('Введите Matrix ID', isError: true);
      return;
    }
    if (!userId.startsWith('@') || !userId.contains(':')) {
      context.showSnackBar('Неверный Matrix ID (напр. @user:matrix.org)',
          isError: true);
      return;
    }

    setState(() => _isCreating = true);
    try {
      final matrix = ref.read(matrixServiceProvider);
      final roomId = await matrix.createDirectChat(userId);
      if (mounted) {
        context.go('/chat/$roomId');
      }
    } catch (e) {
      if (mounted) {
        final msg = e.toString();
        if (msg.contains('M_FORBIDDEN') && msg.contains('already in the room')) {
          // DM already exists, find it and navigate
          final matrix = ref.read(matrixServiceProvider);
          final existingId = matrix.client.getDirectChatFromUserId(userId);
          if (existingId != null && mounted) {
            context.go('/chat/$existingId');
            return;
          }
        }
        context.showSnackBar('Не удалось создать чат: $msg', isError: true);
      }
    } finally {
      if (mounted) setState(() => _isCreating = false);
    }
  }

  Future<void> _createGroup() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      context.showSnackBar('Введите название комнаты', isError: true);
      return;
    }

    setState(() => _isCreating = true);
    try {
      final matrix = ref.read(matrixServiceProvider);
      final roomId = await matrix.createGroupChat(
        name: name,
        topic: _topicController.text.trim().isNotEmpty
            ? _topicController.text.trim()
            : null,
      );
      if (mounted) {
        context.go('/chat/$roomId');
      }
    } catch (e) {
      if (mounted) {
        context.showSnackBar('Не удалось создать комнату: ${e.toString()}',
            isError: true);
      }
    } finally {
      if (mounted) setState(() => _isCreating = false);
    }
  }
}
