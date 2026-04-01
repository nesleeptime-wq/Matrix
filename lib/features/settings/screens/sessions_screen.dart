import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:matrix/matrix.dart' as matrix_sdk;
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/extensions/build_context_ext.dart';
import '../../../core/extensions/datetime_ext.dart';
import '../../../providers/providers.dart';

class SessionsScreen extends ConsumerStatefulWidget {
  const SessionsScreen({super.key});

  @override
  ConsumerState<SessionsScreen> createState() => _SessionsScreenState();
}

class _SessionsScreenState extends ConsumerState<SessionsScreen> {
  List<matrix_sdk.Device>? _devices;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadDevices();
  }

  Future<void> _loadDevices() async {
    try {
      final matrix = ref.read(matrixServiceProvider);
      final devices = await matrix.client.getDevices();
      if (mounted) {
        setState(() {
          _devices = devices;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
        context.showSnackBar('Не удалось загрузить сессии', isError: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final matrix = ref.read(matrixServiceProvider);
    final currentDeviceId = matrix.client.deviceID;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Активные сессии'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _devices == null || _devices!.isEmpty
              ? Center(
                  child: Text(
                    'Сессии не найдены',
                    style: NexusTypography.bodyMedium.copyWith(
                      color: context.textTertiary,
                    ),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadDevices,
                  child: ListView(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    children: [
                      // Current session
                      _SectionHeader('Текущая сессия'),
                      ..._devices!
                          .where((d) => d.deviceId == currentDeviceId)
                          .map((d) => _DeviceCard(
                                device: d,
                                isCurrent: true,
                                onDelete: null,
                              )),
                      const SizedBox(height: 20),

                      // Other sessions
                      if (_devices!.any((d) => d.deviceId != currentDeviceId))
                        ...[
                          Row(
                            children: [
                              _SectionHeader('Другие сессии'),
                              const Spacer(),
                              TextButton(
                                onPressed: () =>
                                    _confirmRemoveAll(context, currentDeviceId),
                                child: Text(
                                  'Удалить все',
                                  style: NexusTypography.labelSmall.copyWith(
                                    color: NexusColors.error,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          ..._devices!
                              .where((d) => d.deviceId != currentDeviceId)
                              .map((d) => Padding(
                                    padding: const EdgeInsets.only(bottom: 8),
                                    child: _DeviceCard(
                                      device: d,
                                      isCurrent: false,
                                      onDelete: () =>
                                          _confirmRemove(context, d),
                                    ),
                                  )),
                        ],
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
    );
  }

  void _confirmRemove(BuildContext context, matrix_sdk.Device device) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Удалить сессию?'),
        content: Text(
            'Удалить "${device.displayName ?? device.deviceId}" из аккаунта?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                final matrix = ref.read(matrixServiceProvider);
                await matrix.client
                    .deleteDevice(device.deviceId, auth: null);
                _loadDevices();
              } catch (e) {
                if (mounted) {
                  context.showSnackBar('Не удалось удалить сессию',
                      isError: true);
                }
              }
            },
            child: const Text('Удалить',
                style: TextStyle(color: NexusColors.error)),
          ),
        ],
      ),
    );
  }

  void _confirmRemoveAll(BuildContext context, String? currentDeviceId) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Удалить все другие сессии?'),
        content: const Text(
            'Все другие устройства будут отключены. Останется только текущая сессия.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                final matrix = ref.read(matrixServiceProvider);
                final otherDevices = _devices!
                    .where((d) => d.deviceId != currentDeviceId)
                    .map((d) => d.deviceId)
                    .toList();
                await matrix.client.deleteDevices(otherDevices, auth: null);
                _loadDevices();
              } catch (e) {
                if (mounted) {
                  context.showSnackBar('Не удалось удалить сессии',
                      isError: true);
                }
              }
            },
            child: const Text('Удалить все',
                style: TextStyle(color: NexusColors.error)),
          ),
        ],
      ),
    );
  }
}

class _DeviceCard extends StatelessWidget {
  final matrix_sdk.Device device;
  final bool isCurrent;
  final VoidCallback? onDelete;

  const _DeviceCard({
    required this.device,
    required this.isCurrent,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final name = device.displayName ?? 'Неизвестное устройство';
    final lastSeen = device.lastSeenTs;

    IconData deviceIcon;
    final lowerName = name.toLowerCase();
    if (lowerName.contains('android') || lowerName.contains('mobile')) {
      deviceIcon = Icons.phone_android_rounded;
    } else if (lowerName.contains('ios') || lowerName.contains('iphone')) {
      deviceIcon = Icons.phone_iphone_rounded;
    } else if (lowerName.contains('web') || lowerName.contains('browser')) {
      deviceIcon = Icons.language_rounded;
    } else if (lowerName.contains('desktop') || lowerName.contains('electron')) {
      deviceIcon = Icons.desktop_windows_rounded;
    } else {
      deviceIcon = Icons.devices_rounded;
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isCurrent
            ? NexusColors.brand.withAlpha(12)
            : context.cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isCurrent
              ? NexusColors.brand.withAlpha(60)
              : context.borderColor,
          width: isCurrent ? 1 : 0.5,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: isCurrent
                  ? NexusColors.brand.withAlpha(25)
                  : NexusColors.brand.withAlpha(15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              deviceIcon,
              color: isCurrent ? NexusColors.brand : context.textSecondary,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        name,
                        style: NexusTypography.bodyMedium.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (isCurrent) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: NexusColors.brand.withAlpha(30),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'Текущая',
                          style: NexusTypography.labelSmall.copyWith(
                            color: NexusColors.brand,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  device.deviceId,
                  style: NexusTypography.bodySmall.copyWith(
                    color: context.textTertiary,
                    fontSize: 11,
                  ),
                ),
                if (lastSeen != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    'Последняя активность: ${DateTime.fromMillisecondsSinceEpoch(lastSeen).chatListTimestamp}',
                    style: NexusTypography.bodySmall.copyWith(
                      color: context.textTertiary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (onDelete != null)
            IconButton(
              onPressed: onDelete,
              icon: Icon(Icons.delete_outline_rounded,
                  color: NexusColors.error.withAlpha(180), size: 20),
              tooltip: 'Удалить сессию',
            ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title.toUpperCase(),
        style: NexusTypography.labelSmall.copyWith(
          color: context.textTertiary,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.0,
        ),
      ),
    );
  }
}
