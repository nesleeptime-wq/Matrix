import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../app/theme/app_typography.dart';
import '../extensions/build_context_ext.dart';
import '../extensions/string_ext.dart';

class NexusAvatar extends StatelessWidget {
  final String? uri;
  final String name;
  final double size;
  final bool showPresence;
  final Color? presenceColor;
  final VoidCallback? onTap;

  const NexusAvatar({
    super.key,
    this.uri,
    required this.name,
    this.size = 48,
    this.showPresence = false,
    this.presenceColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final initials = name.initials;
    final colors = _avatarColor(name);

    Widget avatar;
    if (uri != null && uri!.isNotEmpty) {
      avatar = CachedNetworkImage(
        imageUrl: uri!,
        width: size,
        height: size,
        fit: BoxFit.cover,
        placeholder: (_, __) => _InitialsAvatar(
          initials: initials,
          size: size,
          colors: colors,
        ),
        errorWidget: (_, __, ___) => _InitialsAvatar(
          initials: initials,
          size: size,
          colors: colors,
        ),
      );
    } else {
      avatar = _InitialsAvatar(
        initials: initials,
        size: size,
        colors: colors,
      );
    }

    Widget result = ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.32),
      child: SizedBox(width: size, height: size, child: avatar),
    );

    if (showPresence && presenceColor != null) {
      result = Stack(
        clipBehavior: Clip.none,
        children: [
          result,
          Positioned(
            right: -1,
            bottom: -1,
            child: Container(
              width: size * 0.28,
              height: size * 0.28,
              decoration: BoxDecoration(
                color: presenceColor,
                shape: BoxShape.circle,
                border: Border.all(
                  color: context.bgColor,
                  width: 2,
                ),
              ),
            ),
          ),
        ],
      );
    }

    if (onTap != null) {
      return GestureDetector(onTap: onTap, child: result);
    }
    return result;
  }

  static (Color bg, Color fg) _avatarColor(String name) {
    final hash = name.hashCode.abs();
    const palette = [
      (Color(0xFF6C5CE7), Colors.white),
      (Color(0xFF00D2FF), Color(0xFF0A0A10)),
      (Color(0xFFFF6B9D), Colors.white),
      (Color(0xFF00E676), Color(0xFF0A0A10)),
      (Color(0xFFFFA726), Color(0xFF0A0A10)),
      (Color(0xFFAB47BC), Colors.white),
      (Color(0xFF26C6DA), Color(0xFF0A0A10)),
      (Color(0xFFEF5350), Colors.white),
      (Color(0xFF66BB6A), Color(0xFF0A0A10)),
      (Color(0xFF5C6BC0), Colors.white),
      (Color(0xFFEC407A), Colors.white),
      (Color(0xFF42A5F5), Colors.white),
    ];
    return palette[hash % palette.length];
  }
}

class _InitialsAvatar extends StatelessWidget {
  final String initials;
  final double size;
  final (Color bg, Color fg) colors;

  const _InitialsAvatar({
    required this.initials,
    required this.size,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            colors.$1,
            colors.$1.withAlpha(180),
          ],
        ),
      ),
      child: Text(
        initials,
        style: NexusTypography.labelLarge.copyWith(
          color: colors.$2,
          fontSize: size * 0.36,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
