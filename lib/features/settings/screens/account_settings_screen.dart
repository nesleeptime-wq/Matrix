import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/extensions/build_context_ext.dart';
import '../../../providers/providers.dart';

class AccountSettingsScreen extends ConsumerStatefulWidget {
  const AccountSettingsScreen({super.key});

  @override
  ConsumerState<AccountSettingsScreen> createState() =>
      _AccountSettingsScreenState();
}

class _AccountSettingsScreenState extends ConsumerState<AccountSettingsScreen> {
  final _displayNameController = TextEditingController();
  bool _isChangingName = false;

  @override
  void initState() {
    super.initState();
    final matrix = ref.read(matrixServiceProvider);
    _displayNameController.text = matrix.displayName;
  }

  @override
  void dispose() {
    _displayNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final matrix = ref.read(matrixServiceProvider);
    final userId = matrix.userId ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Аккаунт'),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        children: [
          // Display name
          _SectionHeader('Имя'),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: context.cardColor,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: context.borderColor, width: 0.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _displayNameController,
                  decoration: InputDecoration(
                    hintText: 'Введите имя',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _isChangingName ? null : _changeDisplayName,
                    child: _isChangingName
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white),
                          )
                        : const Text('Обновить имя'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Matrix ID
          _SectionHeader('Matrix ID'),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: context.cardColor,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: context.borderColor, width: 0.5),
            ),
            child: Row(
              children: [
                Icon(Icons.alternate_email_rounded,
                    color: context.textTertiary, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: SelectableText(
                    userId,
                    style: NexusTypography.bodyMedium,
                  ),
                ),
                IconButton(
                  onPressed: () {
                    // Copy to clipboard
                  },
                  icon: Icon(Icons.copy_rounded,
                      size: 18, color: context.textTertiary),
                  tooltip: 'Copy',
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Change password
          _SectionHeader('Пароль'),
          Container(
            decoration: BoxDecoration(
              color: context.cardColor,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: context.borderColor, width: 0.5),
            ),
            child: ListTile(
              leading: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: NexusColors.brand.withAlpha(20),
                  borderRadius: BorderRadius.circular(10),
                ),
                child:
                    const Icon(Icons.key_rounded, size: 20, color: NexusColors.brand),
              ),
              title: const Text('Сменить пароль'),
              subtitle: Text(
                'Обновите пароль аккаунта',
                style: NexusTypography.bodySmall
                    .copyWith(color: context.textTertiary),
              ),
              trailing: Icon(Icons.chevron_right_rounded,
                  color: context.textTertiary, size: 20),
              onTap: () => _showChangePassword(context),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
            ),
          ),
          const SizedBox(height: 32),

          // Danger zone
          _SectionHeader('Опасная зона'),
          Container(
            decoration: BoxDecoration(
              color: NexusColors.error.withAlpha(8),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                  color: NexusColors.error.withAlpha(40), width: 0.5),
            ),
            child: ListTile(
              leading: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: NexusColors.error.withAlpha(20),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.delete_forever_rounded,
                    size: 20, color: NexusColors.error),
              ),
              title: Text(
                'Деактивировать аккаунт',
                style: NexusTypography.bodyMedium
                    .copyWith(color: NexusColors.error),
              ),
              subtitle: Text(
                'Удалить аккаунт навсегда',
                style: NexusTypography.bodySmall
                    .copyWith(color: NexusColors.error.withAlpha(180)),
              ),
              trailing: Icon(Icons.chevron_right_rounded,
                  color: NexusColors.error.withAlpha(120), size: 20),
              onTap: () => _confirmDeactivate(context),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Future<void> _changeDisplayName() async {
    final name = _displayNameController.text.trim();
    if (name.isEmpty) return;
    setState(() => _isChangingName = true);
    try {
      final matrix = ref.read(matrixServiceProvider);
      await matrix.client.setProfileField(
        matrix.client.userID!,
        'displayname',
        {'displayname': name},
      );
      if (mounted) {
        context.showSnackBar('Имя обновлено');
      }
    } catch (e) {
      if (mounted) {
        context.showSnackBar('Не удалось обновить имя', isError: true);
      }
    } finally {
      if (mounted) setState(() => _isChangingName = false);
    }
  }

  void _showChangePassword(BuildContext context) {
    final oldPw = TextEditingController();
    final newPw = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Change Password'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: oldPw,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Текущий пароль'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: newPw,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Новый пароль'),
            ),
          ],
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
                final matrix = ref.read(matrixServiceProvider);
                await matrix.client.changePassword(newPw.text,
                    oldPassword: oldPw.text);
                if (mounted) {
                  context.showSnackBar('Пароль изменен');
                }
              } catch (e) {
                if (mounted) {
                  context.showSnackBar('Не удалось сменить пароль',
                      isError: true);
                }
              }
            },
            child: const Text('Сменить'),
          ),
        ],
      ),
    );
  }

  void _confirmDeactivate(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Деактивировать аккаунт?'),
        content: const Text(
            'Это необратимо. Все ваши данные будут удалены навсегда.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              // TODO: implement account deactivation
            },
            child: const Text('Деактивировать',
                style: TextStyle(color: NexusColors.error)),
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
