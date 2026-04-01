import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:matrix/matrix.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import '../core/constants/app_constants.dart';

class MatrixService {
  Client? _client;

  Client get client {
    if (_client == null) throw StateError('MatrixService не инициализирован');
    return _client!;
  }

  bool get isInitialized => _client != null;
  bool get isLoggedIn => _client?.isLogged() ?? false;

  Future<void> init() async {
    final dbPath = await getDatabasesPath();
    final sqfliteDb = await openDatabase('$dbPath/${AppConstants.clientName}.db');
    final dir = await getApplicationSupportDirectory();

    final db = await MatrixSdkDatabase.init(
      AppConstants.clientName,
      database: sqfliteDb,
      fileStorageLocation: dir.uri,
    );

    _client = Client(
      AppConstants.clientName,
      database: db,
      supportedLoginTypes: {
        AuthenticationTypes.password,
        AuthenticationTypes.sso,
      },
      logLevel: kDebugMode ? Level.verbose : Level.warning,
    );

    await _client!.init(
      waitForFirstSync: true,
      waitUntilLoadCompletedLoaded: true,
    );
  }

  Future<void> setHomeserver(String url) async {
    final uri = Uri.parse(url);
    try {
      await client.checkHomeserver(uri, checkWellKnown: true);
    } catch (e) {
      // If well-known fails, try without it
      debugPrint('Well-known lookup failed, trying direct: $e');
      await client.checkHomeserver(uri, checkWellKnown: false);
    }
  }

  Future<LoginResponse> login({
    required String username,
    required String password,
  }) async {
    return await client.login(
      LoginType.mLoginPassword,
      identifier: AuthenticationUserIdentifier(user: username),
      password: password,
      initialDeviceDisplayName: AppConstants.clientName,
    );
  }

  Future<void> register({
    required String username,
    required String password,
  }) async {
    // First try simple registration (servers with no UIA or dummy-only)
    try {
      await client.register(
        username: username,
        password: password,
        initialDeviceDisplayName: AppConstants.clientName,
        auth: AuthenticationData(type: AuthenticationTypes.dummy),
      );
      return;
    } on MatrixException catch (e) {
      // 401 means UIA is required with interactive stages
      if (e.requireAdditionalAuthentication) {
        // Check if server supports a dummy-only flow (no captcha required)
        final flows = e.authenticationFlows;
        final hasDummyOnlyFlow = flows?.any(
          (flow) => flow.stages.length == 1 && 
                    flow.stages.first == AuthenticationTypes.dummy,
        ) ?? false;
        
        if (hasDummyOnlyFlow) {
          // Retry with session from the 401 response
          final session = e.session;
          await client.register(
            username: username,
            password: password,
            initialDeviceDisplayName: AppConstants.clientName,
            auth: AuthenticationData(
              type: AuthenticationTypes.dummy,
              session: session,
            ),
          );
          return;
        }
        
        // Server requires captcha/terms/recaptcha - not supported yet
        throw Exception(
          'Сервер требует дополнительную верификацию (капча/условия), '
          'которая пока не поддерживается. Попробуйте другой сервер.',
        );
      }
      rethrow;
    }
  }

  Future<void> logout() async {
    await client.logout();
  }

  Future<void> dispose() async {
    await _client?.dispose();
    _client = null;
  }

  // ── Room helpers ───────────────────────────────────────────

  List<Room> get rooms => client.rooms;

  List<Room> get directChats =>
      rooms.where((r) => r.isDirectChat).toList()
        ..sort(_roomSort);

  List<Room> get groupChats =>
      rooms.where((r) => !r.isDirectChat && !r.isSpace).toList()
        ..sort(_roomSort);

  List<Room> get spaces =>
      rooms.where((r) => r.isSpace).toList()..sort(_roomSort);

  Room? getRoom(String roomId) {
    try {
      return client.getRoomById(roomId);
    } catch (_) {
      return null;
    }
  }

  Future<String> createDirectChat(String targetUserId) async {
    // Check if DM already exists with this user
    final existingRoomId = client.getDirectChatFromUserId(targetUserId);
    if (existingRoomId != null) {
      return existingRoomId;
    }
    final roomId = await client.startDirectChat(targetUserId);
    // Ensure m.direct account data is properly set
    final room = client.getRoomById(roomId);
    if (room != null && !room.isDirectChat) {
      await room.addToDirectChat(targetUserId);
    }
    return roomId;
  }

  Future<String> createGroupChat({
    required String name,
    String? topic,
    List<String> inviteIds = const [],
    bool isPublic = false,
  }) async {
    return await client.createGroupChat(
      groupName: name,
      invite: inviteIds,
      visibility: isPublic ? Visibility.public : Visibility.private,
    );
  }

  // ── Media helpers ──────────────────────────────────────────

  // ignore: deprecated_member_use
  Uri? thumbnailUri(Uri? mxcUri, {int width = 256, int height = 256}) {
    if (mxcUri == null) return null;
    // ignore: deprecated_member_use
    return mxcUri.getThumbnail(
      client,
      width: width,
      height: height,
      method: ThumbnailMethod.crop,
    );
  }

  // ignore: deprecated_member_use
  Uri? contentUri(Uri? mxcUri) {
    if (mxcUri == null) return null;
    // ignore: deprecated_member_use
    return mxcUri.getDownloadLink(client);
  }

  // ── Sorting ────────────────────────────────────────────────

  int _roomSort(Room a, Room b) {
    final aTime = a.lastEvent?.originServerTs ?? DateTime(1970);
    final bTime = b.lastEvent?.originServerTs ?? DateTime(1970);
    return bTime.compareTo(aTime);
  }

  // ── Sync stream ────────────────────────────────────────────

  Stream<SyncUpdate> get onSync => client.onSync.stream;
  Stream<SyncStatusUpdate> get onSyncStatus => client.onSyncStatus.stream;
  SyncStatusUpdate? get syncStatus => client.onSyncStatus.value;

  // ── User info ──────────────────────────────────────────────

  String? get userId => client.userID;
  String get displayName {
    try {
      return client.rooms
              .where((r) => r.isDirectChat)
              .expand((r) => r.getParticipants())
              .firstWhere((u) => u.id == userId)
              .displayName ??
          userId?.split(':').first.replaceFirst('@', '') ??
          'User';
    } catch (_) {
      return userId?.split(':').first.replaceFirst('@', '') ?? 'User';
    }
  }

  Uri? get avatarUrl {
    try {
      return client.rooms
          .expand((r) => r.getParticipants())
          .firstWhere((u) => u.id == userId)
          .avatarUrl;
    } catch (_) {
      return null;
    }
  }

  String? avatarUrlString({int size = 256}) {
    final url = avatarUrl;
    if (url == null) return null;
    return thumbnailUri(url, width: size, height: size)?.toString();
  }
}
