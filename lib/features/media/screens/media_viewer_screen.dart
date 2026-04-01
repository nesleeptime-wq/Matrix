import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../app/theme/app_typography.dart';

class MediaViewerScreen extends StatefulWidget {
  final String? url;
  final String? heroTag;
  final String? title;

  const MediaViewerScreen({
    super.key,
    this.url,
    this.heroTag,
    this.title,
  });

  @override
  State<MediaViewerScreen> createState() => _MediaViewerScreenState();
}

class _MediaViewerScreenState extends State<MediaViewerScreen> {
  final _transformationController = TransformationController();
  bool _showControls = true;

  @override
  void dispose() {
    _transformationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onTap: () => setState(() => _showControls = !_showControls),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Image
            Center(
              child: InteractiveViewer(
                transformationController: _transformationController,
                minScale: 0.5,
                maxScale: 4.0,
                child: widget.url != null
                    ? Hero(
                        tag: widget.heroTag ?? widget.url!,
                        child: CachedNetworkImage(
                          imageUrl: widget.url!,
                          fit: BoxFit.contain,
                          placeholder: (_, __) => const Center(
                            child: CircularProgressIndicator(
                              color: Colors.white54,
                            ),
                          ),
                          errorWidget: (_, __, ___) => Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.broken_image_rounded,
                                  color: Colors.white38, size: 64),
                              const SizedBox(height: 12),
                              Text(
                                'Не удалось загрузить изображение',
                                style: NexusTypography.bodyMedium.copyWith(
                                  color: Colors.white54,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.image_not_supported_rounded,
                              color: Colors.white38, size: 64),
                          const SizedBox(height: 12),
                          Text(
                            'Нет изображения',
                            style: NexusTypography.bodyMedium.copyWith(
                              color: Colors.white54,
                            ),
                          ),
                        ],
                      ),
              ),
            ),

            // Top bar
            AnimatedPositioned(
              duration: const Duration(milliseconds: 200),
              top: _showControls ? 0 : -100,
              left: 0,
              right: 0,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withAlpha(180),
                      Colors.transparent,
                    ],
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back_rounded,
                              color: Colors.white),
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                        if (widget.title != null)
                          Expanded(
                            child: Text(
                              widget.title!,
                              style: NexusTypography.titleSmall.copyWith(
                                color: Colors.white,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          )
                        else
                          const Spacer(),
                        IconButton(
                          icon: const Icon(Icons.share_rounded,
                              color: Colors.white),
                          onPressed: () {
                            // TODO: share
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.download_rounded,
                              color: Colors.white),
                          onPressed: () {
                            // TODO: download
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Bottom actions
            AnimatedPositioned(
              duration: const Duration(milliseconds: 200),
              bottom: _showControls ? 0 : -80,
              left: 0,
              right: 0,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      Colors.black.withAlpha(180),
                      Colors.transparent,
                    ],
                  ),
                ),
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _BottomAction(
                          icon: Icons.zoom_in_rounded,
                          label: 'Увеличить',
                          onTap: () {
                            final currentScale =
                                _transformationController.value.getMaxScaleOnAxis();
                            final newScale =
                                (currentScale + 0.5).clamp(0.5, 4.0);
                            _transformationController.value =
                                Matrix4.identity()..scale(newScale);
                          },
                        ),
                        const SizedBox(width: 24),
                        _BottomAction(
                          icon: Icons.zoom_out_rounded,
                          label: 'Уменьшить',
                          onTap: () {
                            final currentScale =
                                _transformationController.value.getMaxScaleOnAxis();
                            final newScale =
                                (currentScale - 0.5).clamp(0.5, 4.0);
                            _transformationController.value =
                                Matrix4.identity()..scale(newScale);
                          },
                        ),
                        const SizedBox(width: 24),
                        _BottomAction(
                          icon: Icons.fit_screen_rounded,
                          label: 'Сброс',
                          onTap: () {
                            _transformationController.value = Matrix4.identity();
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BottomAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _BottomAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white70, size: 24),
          const SizedBox(height: 4),
          Text(
            label,
            style: NexusTypography.labelSmall.copyWith(
              color: Colors.white60,
            ),
          ),
        ],
      ),
    );
  }
}
