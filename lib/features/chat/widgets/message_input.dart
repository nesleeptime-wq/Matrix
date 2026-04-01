import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:matrix/matrix.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:mime/mime.dart';
import 'package:geolocator/geolocator.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/extensions/build_context_ext.dart';

class MessageInput extends StatefulWidget {
  final Room room;
  final Event? replyTo;
  final Event? editEvent;
  final VoidCallback? onSent;

  const MessageInput({
    super.key,
    required this.room,
    this.replyTo,
    this.editEvent,
    this.onSent,
  });

  @override
  State<MessageInput> createState() => _MessageInputState();
}

class _MessageInputState extends State<MessageInput> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  bool _isSending = false;
  bool _showAttachMenu = false;
  Timer? _typingTimer;

  @override
  void initState() {
    super.initState();
    if (widget.editEvent != null) {
      _controller.text = widget.editEvent!.plaintextBody;
    }
  }

  @override
  void didUpdateWidget(covariant MessageInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.editEvent != null && oldWidget.editEvent != widget.editEvent) {
      _controller.text = widget.editEvent!.plaintextBody;
      _focusNode.requestFocus();
    }
    if (widget.replyTo != null && oldWidget.replyTo != widget.replyTo) {
      _focusNode.requestFocus();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    _typingTimer?.cancel();
    super.dispose();
  }

  void _onTextChanged(String text) {
    setState(() {});
    // Typing indicator
    _typingTimer?.cancel();
    if (text.isNotEmpty) {
      widget.room.setTyping(true, timeout: 4000);
      _typingTimer = Timer(const Duration(seconds: 4), () {
        widget.room.setTyping(false);
      });
    } else {
      widget.room.setTyping(false);
    }
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _isSending) return;

    setState(() => _isSending = true);
    _controller.clear();
    widget.room.setTyping(false);

    try {
      // Disable command parsing so /start, /hoho etc. are sent as-is
      if (widget.editEvent != null) {
        await widget.editEvent!.room.sendTextEvent(
          text,
          editEventId: widget.editEvent!.eventId,
          parseCommands: false,
        );
      } else if (widget.replyTo != null) {
        await widget.room.sendTextEvent(
          text,
          inReplyTo: widget.replyTo,
          parseCommands: false,
        );
      } else {
        await widget.room.sendTextEvent(text, parseCommands: false);
      }
      widget.onSent?.call();
    } catch (e) {
      if (mounted) {
        context.showNexusSnackBar('Не удалось отправить сообщение', isError: true);
        _controller.text = text;
      }
    }

    if (mounted) setState(() => _isSending = false);
  }

  Future<void> _pickImage() async {
    setState(() => _showAttachMenu = false);
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (image == null) return;
    await _showCaptionDialog(File(image.path), image.name);
  }

  Future<void> _takePhoto() async {
    setState(() => _showAttachMenu = false);
    final picker = ImagePicker();
    final photo = await picker.pickImage(source: ImageSource.camera, imageQuality: 85);
    if (photo == null) return;
    await _showCaptionDialog(File(photo.path), photo.name);
  }

  Future<void> _pickFile() async {
    setState(() => _showAttachMenu = false);
    final result = await FilePicker.platform.pickFiles();
    if (result == null || result.files.isEmpty) return;
    final file = result.files.first;
    if (file.path == null) return;
    final f = File(file.path!);
    final mime = lookupMimeType(file.name) ?? '';
    if (mime.startsWith('image/')) {
      await _showCaptionDialog(f, file.name);
    } else {
      await _sendFile(f, file.name);
    }
  }

  Future<void> _showCaptionDialog(File file, String name) async {
    final captionController = TextEditingController();
    final send = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.surfaceColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 12),
                Container(
                  width: 40, height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.withAlpha(80),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  constraints: const BoxConstraints(maxHeight: 250),
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.file(file, fit: BoxFit.contain),
                  ),
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: captionController,
                          decoration: InputDecoration(
                            hintText: 'Добавить подпись...',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(24),
                              borderSide: BorderSide.none,
                            ),
                            filled: true,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          ),
                          maxLines: 3,
                          minLines: 1,
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filled(
                        onPressed: () => Navigator.pop(ctx, true),
                        style: IconButton.styleFrom(backgroundColor: NexusColors.brand),
                        icon: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        );
      },
    );

    if (send == true) {
      final caption = captionController.text.trim();
      await _sendFile(file, name, caption: caption.isEmpty ? null : caption);
    }
    captionController.dispose();
  }

  Future<void> _sendFile(File file, String name, {String? caption}) async {
    setState(() => _isSending = true);
    try {
      final bytes = await file.readAsBytes();
      final mimeType = lookupMimeType(name, headerBytes: bytes) ?? 'application/octet-stream';

      MatrixFile matrixFile;
      if (mimeType.startsWith('image/')) {
        matrixFile = MatrixImageFile(
          bytes: bytes,
          name: name,
          mimeType: mimeType,
        );
      } else if (mimeType.startsWith('video/')) {
        matrixFile = MatrixVideoFile(
          bytes: bytes,
          name: name,
          mimeType: mimeType,
        );
      } else if (mimeType.startsWith('audio/')) {
        matrixFile = MatrixAudioFile(
          bytes: bytes,
          name: name,
          mimeType: mimeType,
        );
      } else {
        matrixFile = MatrixFile(
          bytes: bytes,
          name: name,
          mimeType: mimeType,
        );
      }

      await widget.room.sendFileEvent(
        matrixFile,
        extraContent: caption != null ? {'filename': name} : null,
      );

      // Send caption as a separate text message referencing the file
      if (caption != null && caption.isNotEmpty) {
        await widget.room.sendTextEvent(caption, parseCommands: false);
      }
    } catch (e) {
      if (mounted) {
        context.showNexusSnackBar('Не удалось отправить файл: $e', isError: true);
      }
    }
    if (mounted) setState(() => _isSending = false);
  }

  Future<void> _sendLocation() async {
    setState(() => _showAttachMenu = false);
    try {
      LocationPermission perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) {
        if (mounted) context.showNexusSnackBar('Нет доступа к геолокации', isError: true);
        return;
      }

      if (mounted) context.showNexusSnackBar('Определяем местоположение...');

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      );

      final geoUri = 'geo:${pos.latitude},${pos.longitude}';
      await widget.room.sendEvent({
        'msgtype': 'm.location',
        'body': 'Местоположение: $geoUri',
        'geo_uri': geoUri,
        'org.matrix.msc3488.location': {
          'uri': geoUri,
          'description': 'Моё местоположение',
        },
      });
    } catch (e) {
      if (mounted) {
        context.showNexusSnackBar('Не удалось отправить геолокацию: $e', isError: true);
      }
    }
  }

  Widget _buildCustomContextMenu(BuildContext context, EditableTextState editableTextState) {
    final items = <ContextMenuButtonItem>[
      ContextMenuButtonItem(
        label: 'Вырезать',
        onPressed: () {
          editableTextState.cutSelection(SelectionChangedCause.toolbar);
        },
      ),
      ContextMenuButtonItem(
        label: 'Копировать',
        onPressed: () {
          editableTextState.copySelection(SelectionChangedCause.toolbar);
        },
      ),
      ContextMenuButtonItem(
        label: 'Вставить',
        onPressed: () {
          editableTextState.pasteText(SelectionChangedCause.toolbar);
        },
      ),
      ContextMenuButtonItem(
        label: 'Выделить всё',
        onPressed: () {
          editableTextState.selectAll(SelectionChangedCause.toolbar);
        },
      ),
      // Formatting options
      ContextMenuButtonItem(
        label: '𝐁 Жирный',
        onPressed: () {
          _wrapSelection('**');
          editableTextState.hideToolbar();
        },
      ),
      ContextMenuButtonItem(
        label: '𝐼 Курсив',
        onPressed: () {
          _wrapSelection('_');
          editableTextState.hideToolbar();
        },
      ),
      ContextMenuButtonItem(
        label: '</> Код',
        onPressed: () {
          _wrapSelection('`');
          editableTextState.hideToolbar();
        },
      ),
      ContextMenuButtonItem(
        label: '~~ Зачёркнутый',
        onPressed: () {
          _wrapSelection('~~');
          editableTextState.hideToolbar();
        },
      ),
    ];

    return AdaptiveTextSelectionToolbar.buttonItems(
      anchors: editableTextState.contextMenuAnchors,
      buttonItems: items,
    );
  }

  void _wrapSelection(String marker) {
    final text = _controller.text;
    final sel = _controller.selection;
    if (!sel.isValid || sel.isCollapsed) return;
    final selected = text.substring(sel.start, sel.end);
    final newText = text.replaceRange(sel.start, sel.end, '$marker$selected$marker');
    _controller.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: sel.start + marker.length + selected.length + marker.length),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasText = _controller.text.trim().isNotEmpty;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Attach menu
        if (_showAttachMenu) _buildAttachMenu(),
        // Input bar
        Container(
          padding: EdgeInsets.only(
            left: 8,
            right: 8,
            top: 8,
            bottom: MediaQuery.of(context).padding.bottom + 8,
          ),
          decoration: BoxDecoration(
            color: context.surfaceColor,
            border: Border(
              top: BorderSide(color: context.dividerColor, width: 0.5),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // Attach button
              IconButton(
                onPressed: () =>
                    setState(() => _showAttachMenu = !_showAttachMenu),
                icon: AnimatedRotation(
                  duration: const Duration(milliseconds: 200),
                  turns: _showAttachMenu ? 0.125 : 0,
                  child: Icon(
                    Icons.add_rounded,
                    color: _showAttachMenu
                        ? NexusColors.brand
                        : context.textTertiary,
                  ),
                ),
              ),

              // Text field
              Expanded(
                child: Container(
                  constraints: const BoxConstraints(maxHeight: 120),
                  decoration: BoxDecoration(
                    color: context.isDark
                        ? NexusColors.darkSurfaceVariant
                        : NexusColors.lightSurfaceVariant,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: TextField(
                    controller: _controller,
                    focusNode: _focusNode,
                    onChanged: _onTextChanged,
                    onSubmitted: (_) => _send(),
                    maxLines: 5,
                    minLines: 1,
                    textCapitalization: TextCapitalization.sentences,
                    contextMenuBuilder: (context, editableTextState) {
                      return _buildCustomContextMenu(context, editableTextState);
                    },
                    style: NexusTypography.bodyLarge.copyWith(
                      color: context.textPrimary,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Сообщение...',
                      hintStyle: NexusTypography.bodyLarge.copyWith(
                        color: context.textTertiary,
                      ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 4),

              // Send button
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 44,
                height: 44,
                child: hasText
                    ? IconButton(
                        onPressed: _isSending ? null : _send,
                        style: IconButton.styleFrom(
                          backgroundColor: NexusColors.brand,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(22),
                          ),
                        ),
                        icon: _isSending
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.send_rounded,
                                color: Colors.white, size: 20),
                      )
                    : IconButton(
                        onPressed: () {
                          // TODO: voice message
                        },
                        icon: Icon(Icons.mic_rounded,
                            color: context.textTertiary),
                      ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAttachMenu() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: context.surfaceColor,
        border: Border(
          top: BorderSide(color: context.dividerColor, width: 0.5),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _AttachOption(
            icon: Icons.image_rounded,
            label: 'Галерея',
            color: NexusColors.brand,
            onTap: _pickImage,
          ),
          _AttachOption(
            icon: Icons.camera_alt_rounded,
            label: 'Камера',
            color: NexusColors.accent,
            onTap: _takePhoto,
          ),
          _AttachOption(
            icon: Icons.insert_drive_file_rounded,
            label: 'Файл',
            color: NexusColors.accentWarm,
            onTap: _pickFile,
          ),
          _AttachOption(
            icon: Icons.location_on_rounded,
            label: 'Место',
            color: NexusColors.success,
            onTap: _sendLocation,
          ),
        ],
      ),
    );
  }
}

class _AttachOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _AttachOption({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: color.withAlpha(25),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: NexusTypography.labelSmall.copyWith(
              color: context.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
