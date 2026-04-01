import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:matrix/matrix.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/extensions/build_context_ext.dart';
import '../../../core/widgets/nexus_avatar.dart';
import '../../../core/widgets/nexus_empty_state.dart';
import '../../../providers/providers.dart';

class SpacesScreen extends ConsumerWidget {
  const SpacesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final matrix = ref.read(matrixServiceProvider);
    final spaces = matrix.spaces;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 16, 8),
              child: Row(
                children: [
                  Text(
                    'Пространства',
                    style: NexusTypography.headlineMedium.copyWith(
                      color: context.textPrimary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => context.push('/create-room'),
                    icon: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: NexusColors.brand.withAlpha(20),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.add_rounded,
                          color: NexusColors.brand, size: 22),
                    ),
                  ),
                ],
              ),
            ),

            // Content
            Expanded(
              child: spaces.isEmpty
                  ? const NexusEmptyState(
                      icon: Icons.workspaces_rounded,
                      title: 'Пока нет пространств',
                      subtitle:
                          'Пространства помогают организовать комнаты и людей. Создайте первое.',
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: spaces.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final space = spaces[index];
                        final childRooms = space.spaceChildren;

                        return Container(
                          decoration: BoxDecoration(
                            color: context.cardColor,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: context.borderColor,
                              width: 0.5,
                            ),
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: () => context.push('/chat/${space.id}'),
                              borderRadius: BorderRadius.circular(16),
                              child: Padding(
                                padding: const EdgeInsets.all(14),
                                child: Row(
                                  children: [
                                    NexusAvatar(
                                      uri: space.avatar
                                          ?.getThumbnail(matrix.client,
                                              width: 60, height: 60)
                                          .toString(),
                                      name:
                                          space.getLocalizedDisplayname(),
                                      size: 52,
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            space.getLocalizedDisplayname(),
                                            style: NexusTypography.titleSmall
                                                .copyWith(
                                              color: context.textPrimary,
                                              fontWeight: FontWeight.w600,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 4),
                                          if (space.topic.isNotEmpty)
                                            Text(
                                              space.topic,
                                              style: NexusTypography.bodySmall
                                                  .copyWith(
                                                color: context.textTertiary,
                                              ),
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          const SizedBox(height: 4),
                                          Row(
                                            children: [
                                              Icon(Icons.grid_view_rounded,
                                                  size: 14,
                                                  color:
                                                      context.textTertiary),
                                              const SizedBox(width: 4),
                                              Text(
                                                '${childRooms.length} комнат(ы)',
                                                style: NexusTypography
                                                    .labelSmall
                                                    .copyWith(
                                                  color:
                                                      context.textTertiary,
                                                ),
                                              ),
                                              const SizedBox(width: 12),
                                              Icon(
                                                  Icons
                                                      .people_outline_rounded,
                                                  size: 14,
                                                  color:
                                                      context.textTertiary),
                                              const SizedBox(width: 4),
                                              Text(
                                                '${space.summary.mJoinedMemberCount ?? 0} участник(ов)',
                                                style: NexusTypography
                                                    .labelSmall
                                                    .copyWith(
                                                  color:
                                                      context.textTertiary,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    Icon(Icons.chevron_right_rounded,
                                        color: context.textTertiary, size: 20),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
