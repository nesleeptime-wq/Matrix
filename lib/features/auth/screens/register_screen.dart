import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/extensions/build_context_ext.dart';
import '../../../core/extensions/string_ext.dart';
import '../../../core/widgets/nexus_button.dart';
import '../../../core/widgets/nexus_text_field.dart';
import '../../../providers/providers.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _homeserverController = TextEditingController(text: 'https://matrix.org');
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;
  String? _error;

  @override
  void dispose() {
    _homeserverController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    final username = _usernameController.text.trim();
    final password = _passwordController.text;
    final confirm = _confirmPasswordController.text;
    final homeserver = _homeserverController.text.trim().asHomeserverUrl;

    if (username.isEmpty || password.isEmpty) {
      setState(() => _error = 'Заполните все поля');
      return;
    }
    if (password != confirm) {
      setState(() => _error = 'Пароли не совпадают');
      return;
    }
    if (password.length < 8) {
      setState(() => _error = 'Пароль должен быть не менее 8 символов');
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      await ref.read(authStatusProvider.notifier).register(
            homeserver: homeserver,
            username: username,
            password: password,
          );
      ref.read(storageServiceProvider).setLastHomeserver(homeserver);
    } catch (e) {
      if (mounted) {
        final msg = e.toString();
        String errorMsg = 'Ошибка регистрации: $msg';
        if (msg.contains('M_USER_IN_USE')) errorMsg = 'Это имя пользователя уже занято\n($msg)';
        if (msg.contains('M_INVALID_USERNAME')) errorMsg = 'Неверный формат имени пользователя\n($msg)';
        if (msg.contains('M_EXCLUSIVE')) errorMsg = 'Это имя пользователя зарезервировано';
        if (msg.contains('M_WEAK_PASSWORD')) errorMsg = 'Слишком простой пароль. Попробуйте сложнее\n($msg)';
        if (msg.contains('SocketException')) {
          errorMsg = 'Не удалось подключиться к серверу\n($msg)';
        }
        setState(() {
          _error = errorMsg;
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: context.isDark
                ? [const Color(0xFF0A0A10), const Color(0xFF12102A)]
                : [NexusColors.lightBg, NexusColors.lightSurface],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                // Back button
                IconButton(
                  onPressed: () => context.pop(),
                  icon: const Icon(Icons.arrow_back_rounded),
                  style: IconButton.styleFrom(
                    backgroundColor: context.surfaceColor,
                  ),
                ),
                const SizedBox(height: 24),

                Text(
                  'Создать аккаунт',
                  style: NexusTypography.displaySmall.copyWith(
                    color: context.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Присоединяйтесь к сети Matrix',
                  style: NexusTypography.bodyLarge.copyWith(
                    color: context.textSecondary,
                  ),
                ),
                const SizedBox(height: 32),

                if (_error != null) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: NexusColors.error.withAlpha(20),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: NexusColors.error.withAlpha(50)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.error_outline_rounded,
                            color: NexusColors.error, size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(_error!,
                              style: NexusTypography.bodySmall
                                  .copyWith(color: NexusColors.error)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                NexusTextField(
                  controller: _homeserverController,
                  labelText: 'Сервер',
                  hintText: 'https://matrix.org',
                  prefixIcon: Icons.dns_rounded,
                  keyboardType: TextInputType.url,
                  textInputAction: TextInputAction.next,
                  enabled: !_isLoading,
                ),
                const SizedBox(height: 16),

                NexusTextField(
                  controller: _usernameController,
                  labelText: 'Имя пользователя',
                  hintText: 'Придумайте логин',
                  prefixIcon: Icons.person_rounded,
                  textInputAction: TextInputAction.next,
                  enabled: !_isLoading,
                ),
                const SizedBox(height: 16),

                NexusTextField(
                  controller: _passwordController,
                  labelText: 'Пароль',
                  hintText: 'Не менее 8 символов',
                  prefixIcon: Icons.lock_rounded,
                  obscureText: _obscurePassword,
                  textInputAction: TextInputAction.next,
                  enabled: !_isLoading,
                  suffix: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_off_rounded
                          : Icons.visibility_rounded,
                      size: 20,
                      color: context.textTertiary,
                    ),
                    onPressed: () =>
                        setState(() => _obscurePassword = !_obscurePassword),
                  ),
                ),
                const SizedBox(height: 16),

                NexusTextField(
                  controller: _confirmPasswordController,
                  labelText: 'Подтвердите пароль',
                  hintText: 'Повторите пароль',
                  prefixIcon: Icons.lock_outline_rounded,
                  obscureText: true,
                  textInputAction: TextInputAction.done,
                  enabled: !_isLoading,
                  onSubmitted: (_) => _register(),
                ),
                const SizedBox(height: 32),

                NexusButton(
                  label: 'Создать аккаунт',
                  onPressed: _isLoading ? null : _register,
                  isLoading: _isLoading,
                ),
                const SizedBox(height: 16),

                Center(
                  child: TextButton(
                    onPressed: () => context.pop(),
                    child: RichText(
                      text: TextSpan(
                        text: 'Уже есть аккаунт? ',
                        style: NexusTypography.bodyMedium.copyWith(
                          color: context.textSecondary,
                        ),
                        children: [
                          TextSpan(
                            text: 'Войти',
                            style: TextStyle(
                              color: NexusColors.brand,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
