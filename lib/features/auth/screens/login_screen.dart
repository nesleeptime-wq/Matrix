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

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _homeserverController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;
  String? _error;
  bool _showAdvanced = false;

  @override
  void initState() {
    super.initState();
    _homeserverController.text = ref.read(storageServiceProvider).lastHomeserver;
  }

  @override
  void dispose() {
    _homeserverController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final username = _usernameController.text.trim();
    final password = _passwordController.text;
    final homeserver = _homeserverController.text.trim().asHomeserverUrl;

    if (username.isEmpty || password.isEmpty) {
      setState(() => _error = 'Заполните все поля');
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      await ref.read(authStatusProvider.notifier).login(
            homeserver: homeserver,
            username: username,
            password: password,
          );
      ref.read(storageServiceProvider).setLastHomeserver(homeserver);
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = _formatError(e);
          _isLoading = false;
        });
      }
    }
  }

  String _formatError(Object e) {
    final msg = e.toString();
    if (msg.contains('M_FORBIDDEN')) return 'Неверное имя пользователя или пароль\n($msg)';
    if (msg.contains('M_USER_DEACTIVATED')) return 'Этот аккаунт деактивирован';
    if (msg.contains('M_LIMIT_EXCEEDED')) return 'Слишком много попыток. Подождите и попробуйте снова';
    if (msg.contains('SocketException') || msg.contains('HandshakeException')) {
      return 'Не удалось подключиться к серверу. Проверьте адрес и сеть\n($msg)';
    }
    if (msg.contains('M_UNKNOWN_TOKEN')) return 'Сессия истекла. Войдите снова';
    return 'Ошибка входа: $msg';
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
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: context.screenHeight -
                    context.padding.top -
                    context.padding.bottom -
                    48,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 48),

                  // Header
                  _buildHeader(),
                  const SizedBox(height: 48),

                  // Error
                  if (_error != null) ...[
                    _buildErrorBanner(),
                    const SizedBox(height: 16),
                  ],

                  // Homeserver
                  if (_showAdvanced) ...[
                    NexusTextField(
                      controller: _homeserverController,
                    labelText: 'Сервер',
                      hintText: 'https://matrix.org',
                      prefixIcon: Icons.dns_rounded,
                      keyboardType: TextInputType.url,
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Username
                  NexusTextField(
                    controller: _usernameController,
                    labelText: 'Имя пользователя',
                    hintText: '@user:matrix.org или логин',
                    prefixIcon: Icons.person_rounded,
                    keyboardType: TextInputType.text,
                    textInputAction: TextInputAction.next,
                    enabled: !_isLoading,
                  ),
                  const SizedBox(height: 16),

                  // Password
                  NexusTextField(
                    controller: _passwordController,
                    labelText: 'Пароль',
                    hintText: 'Ваш пароль',
                    prefixIcon: Icons.lock_rounded,
                    obscureText: _obscurePassword,
                    textInputAction: TextInputAction.done,
                    enabled: !_isLoading,
                    onSubmitted: (_) => _login(),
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
                  const SizedBox(height: 8),

                  // Advanced toggle
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () =>
                          setState(() => _showAdvanced = !_showAdvanced),
                      child: Text(
                        _showAdvanced ? 'Скрыть сервер' : 'Сменить сервер',
                        style: NexusTypography.labelMedium.copyWith(
                          color: context.textTertiary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Login button
                  NexusButton(
                    label: 'Войти',
                    onPressed: _isLoading ? null : _login,
                    isLoading: _isLoading,
                  ),
                  const SizedBox(height: 16),

                  // Register link
                  NexusButton.secondary(
                    label: 'Создать аккаунт',
                    onPressed:
                        _isLoading ? null : () => context.push('/auth/register'),
                  ),

                  const SizedBox(height: 32),

                  // Matrix info
                  Center(
                    child: Text(
                      'На базе Matrix - открытый и децентрализованный',
                      style: NexusTypography.bodySmall.copyWith(
                        color: context.textTertiary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Logo
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            gradient: NexusColors.brandGradient,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: NexusColors.brand.withAlpha(60),
                blurRadius: 20,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: const Center(
            child: Text(
              'N',
              style: TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'Welcome Back',
          style: NexusTypography.displaySmall.copyWith(
            color: context.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Sign in to your Matrix account',
          style: NexusTypography.bodyLarge.copyWith(
            color: context.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildErrorBanner() {
    return Container(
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
            child: Text(
              _error!,
              style: NexusTypography.bodySmall
                  .copyWith(color: NexusColors.error),
            ),
          ),
        ],
      ),
    );
  }
}
