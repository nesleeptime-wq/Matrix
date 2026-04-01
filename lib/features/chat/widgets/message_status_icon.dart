import 'package:flutter/material.dart';
import 'package:matrix/matrix.dart';
import '../../../app/theme/app_colors.dart';

class MessageStatusIcon extends StatelessWidget {
  final EventStatus status;

  const MessageStatusIcon({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    return switch (status) {
      EventStatus.error => const Icon(
          Icons.error_outline_rounded,
          size: 14,
          color: NexusColors.error,
        ),
      EventStatus.sending => SizedBox(
          width: 12,
          height: 12,
          child: CircularProgressIndicator(
            strokeWidth: 1.5,
            color: NexusColors.darkTextTertiary.withAlpha(120),
          ),
        ),
      EventStatus.sent => Icon(
          Icons.check_rounded,
          size: 14,
          color: NexusColors.darkTextTertiary.withAlpha(140),
        ),
      EventStatus.synced => Icon(
          Icons.done_all_rounded,
          size: 14,
          color: NexusColors.brand.withAlpha(200),
        ),
    };
  }
}
