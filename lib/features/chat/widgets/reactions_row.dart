import 'package:flutter/material.dart';
import 'package:matrix/matrix.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/extensions/build_context_ext.dart';

class ReactionsRow extends StatelessWidget {
  final Event event;
  final Timeline timeline;

  const ReactionsRow({super.key, required this.event, required this.timeline});

  @override
  Widget build(BuildContext context) {
    final reactions = event.aggregatedEvents(timeline, RelationshipTypes.reaction);
    if (reactions.isEmpty) return const SizedBox.shrink();

    // Group reactions by key
    final Map<String, List<Event>> grouped = {};
    for (final reaction in reactions) {
      final key = reaction.content
              .tryGet<Map<String, dynamic>>('m.relates_to')
              ?['key'] as String? ??
          '';
      if (key.isNotEmpty) {
        grouped.putIfAbsent(key, () => []).add(reaction);
      }
    }

    if (grouped.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Wrap(
        spacing: 4,
        runSpacing: 4,
        children: grouped.entries.map((entry) {
          final isMine = entry.value
              .any((e) => e.senderId == event.room.client.userID);
          return GestureDetector(
            onTap: () {
              if (isMine) {
                // Remove own reaction
                final myReaction = entry.value.firstWhere(
                  (e) => e.senderId == event.room.client.userID,
                );
                event.room.redactEvent(myReaction.eventId);
              } else {
                event.room.sendReaction(event.eventId, entry.key);
              }
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: isMine
                    ? NexusColors.brand.withAlpha(30)
                    : context.surfaceColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isMine
                      ? NexusColors.brand.withAlpha(80)
                      : context.borderColor,
                  width: 0.5,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(entry.key, style: const TextStyle(fontSize: 14)),
                  if (entry.value.length > 1) ...[
                    const SizedBox(width: 4),
                    Text(
                      '${entry.value.length}',
                      style: NexusTypography.labelSmall.copyWith(
                        color: isMine
                            ? NexusColors.brand
                            : context.textTertiary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
