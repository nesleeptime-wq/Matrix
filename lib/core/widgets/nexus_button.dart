import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';

class NexusButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool expanded;
  final NexusButtonVariant variant;
  final IconData? icon;
  final double height;

  const NexusButton({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.expanded = true,
    this.variant = NexusButtonVariant.primary,
    this.icon,
    this.height = 52,
  });

  const NexusButton.secondary({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.expanded = true,
    this.icon,
    this.height = 52,
  }) : variant = NexusButtonVariant.secondary;

  const NexusButton.ghost({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.expanded = true,
    this.icon,
    this.height = 44,
  }) : variant = NexusButtonVariant.ghost;

  const NexusButton.danger({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.expanded = true,
    this.icon,
    this.height = 52,
  }) : variant = NexusButtonVariant.danger;

  @override
  Widget build(BuildContext context) {
    final child = _buildChild(context);

    Widget button;
    switch (variant) {
      case NexusButtonVariant.primary:
        button = _PrimaryButton(
          onPressed: isLoading ? null : onPressed,
          height: height,
          child: child,
        );
      case NexusButtonVariant.secondary:
        button = _SecondaryButton(
          onPressed: isLoading ? null : onPressed,
          height: height,
          child: child,
        );
      case NexusButtonVariant.ghost:
        button = TextButton(
          onPressed: isLoading ? null : onPressed,
          child: child,
        );
      case NexusButtonVariant.danger:
        button = _DangerButton(
          onPressed: isLoading ? null : onPressed,
          height: height,
          child: child,
        );
    }

    return expanded ? SizedBox(width: double.infinity, child: button) : button;
  }

  Widget _buildChild(BuildContext context) {
    if (isLoading) {
      return SizedBox(
        height: 22,
        width: 22,
        child: CircularProgressIndicator(
          strokeWidth: 2.5,
          color: variant == NexusButtonVariant.primary ||
                  variant == NexusButtonVariant.danger
              ? Colors.white
              : NexusColors.brand,
        ),
      );
    }

    final textColor = switch (variant) {
      NexusButtonVariant.primary => Colors.white,
      NexusButtonVariant.danger => Colors.white,
      NexusButtonVariant.secondary => NexusColors.brand,
      NexusButtonVariant.ghost => NexusColors.brand,
    };

    if (icon != null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 20, color: textColor),
          const SizedBox(width: 8),
          Text(label, style: TextStyle(color: textColor)),
        ],
      );
    }
    return Text(label, style: TextStyle(color: textColor));
  }
}

class _PrimaryButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final double height;
  final Widget child;

  const _PrimaryButton({this.onPressed, required this.height, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        gradient: onPressed != null ? NexusColors.brandGradient : null,
        color: onPressed == null ? NexusColors.brand.withAlpha(80) : null,
        borderRadius: BorderRadius.circular(12),
        boxShadow: onPressed != null
            ? [
                BoxShadow(
                  color: NexusColors.brand.withAlpha(80),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(12),
          child: Center(
            child: DefaultTextStyle(
              style: NexusTypography.labelLarge.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

class _SecondaryButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final double height;
  final Widget child;

  const _SecondaryButton({this.onPressed, required this.height, required this.child});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: OutlinedButton(
        onPressed: onPressed,
        child: child,
      ),
    );
  }
}

class _DangerButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final double height;
  final Widget child;

  const _DangerButton({this.onPressed, required this.height, required this.child});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: NexusColors.error,
          foregroundColor: Colors.white,
        ),
        child: child,
      ),
    );
  }
}

enum NexusButtonVariant { primary, secondary, ghost, danger }
