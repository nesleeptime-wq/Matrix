import 'package:flutter/material.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/extensions/build_context_ext.dart';

class ChatListHeader extends StatelessWidget {
  final bool isSearching;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onSearchToggle;
  final VoidCallback onSearchTap;

  const ChatListHeader({
    super.key,
    required this.isSearching,
    required this.onSearchChanged,
    required this.onSearchToggle,
    required this.onSearchTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 16, 8),
      child: Row(
        children: [
          // Title
          Expanded(
            child: Text(
              AppConstants.appName,
              style: NexusTypography.headlineLarge.copyWith(
                color: context.textPrimary,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          // Search
          IconButton(
            onPressed: onSearchTap,
            icon: const Icon(Icons.search_rounded),
            style: IconButton.styleFrom(
              backgroundColor:
                  context.isDark ? NexusColors.darkSurfaceVariant : NexusColors.lightSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
