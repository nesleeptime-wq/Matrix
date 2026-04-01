import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';

extension BuildContextExt on BuildContext {
  ThemeData get theme => Theme.of(this);
  TextTheme get textTheme => theme.textTheme;
  ColorScheme get colorScheme => theme.colorScheme;
  MediaQueryData get mq => MediaQuery.of(this);
  double get screenWidth => mq.size.width;
  double get screenHeight => mq.size.height;
  EdgeInsets get padding => mq.padding;
  bool get isDark => theme.brightness == Brightness.dark;

  Color get textPrimary =>
      isDark ? NexusColors.darkTextPrimary : NexusColors.lightTextPrimary;
  Color get textSecondary =>
      isDark ? NexusColors.darkTextSecondary : NexusColors.lightTextSecondary;
  Color get textTertiary =>
      isDark ? NexusColors.darkTextTertiary : NexusColors.lightTextTertiary;
  Color get surfaceColor =>
      isDark ? NexusColors.darkSurface : NexusColors.lightSurface;
  Color get cardColor =>
      isDark ? NexusColors.darkCard : NexusColors.lightCard;
  Color get borderColor =>
      isDark ? NexusColors.darkBorder : NexusColors.lightBorder;
  Color get dividerColor =>
      isDark ? NexusColors.darkDivider : NexusColors.lightDivider;
  Color get bgColor =>
      isDark ? NexusColors.darkBg : NexusColors.lightBg;
  Color get ownBubble =>
      isDark ? NexusColors.ownBubbleDark : NexusColors.ownBubbleLight;
  Color get otherBubble =>
      isDark ? NexusColors.otherBubbleDark : NexusColors.otherBubbleLight;

  void showNexusSnackBar(
    String message, {
    bool isError = false,
    Duration duration = const Duration(seconds: 3),
  }) {
    ScaffoldMessenger.of(this).hideCurrentSnackBar();
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: duration,
        backgroundColor: isError ? NexusColors.error : null,
      ),
    );
  }

  /// Convenience alias used across screens.
  void showSnackBar(String message, {bool isError = false}) =>
      showNexusSnackBar(message, isError: isError);
}
