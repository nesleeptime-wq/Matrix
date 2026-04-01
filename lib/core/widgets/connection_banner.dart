import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';

class ConnectionBanner extends StatelessWidget {
  final bool isConnected;
  final bool isSyncing;

  const ConnectionBanner({
    super.key,
    required this.isConnected,
    this.isSyncing = false,
  });

  @override
  Widget build(BuildContext context) {
    if (isConnected && !isSyncing) return const SizedBox.shrink();

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: isConnected
            ? NexusColors.info.withAlpha(30)
            : NexusColors.warning.withAlpha(30),
      ),
      child: SafeArea(
        bottom: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (!isConnected) ...[
              Icon(
                Icons.cloud_off_rounded,
                size: 16,
                color: NexusColors.warning,
              ),
              const SizedBox(width: 8),
              Text(
                'Нет соединения',
                style: NexusTypography.labelMedium.copyWith(
                  color: NexusColors.warning,
                ),
              ),
            ] else if (isSyncing) ...[
              SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: NexusColors.info,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Синхронизация...',
                style: NexusTypography.labelMedium.copyWith(
                  color: NexusColors.info,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
