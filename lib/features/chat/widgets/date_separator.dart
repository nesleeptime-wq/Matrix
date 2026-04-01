import 'package:flutter/material.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/extensions/build_context_ext.dart';
import '../../../core/extensions/datetime_ext.dart';

class DateSeparator extends StatelessWidget {
  final DateTime date;

  const DateSeparator({super.key, required this.date});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
          decoration: BoxDecoration(
            color: context.surfaceColor.withAlpha(200),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: context.borderColor.withAlpha(80),
              width: 0.5,
            ),
          ),
          child: Text(
            date.messageDateSeparator,
            style: NexusTypography.labelSmall.copyWith(
              color: context.textTertiary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
