import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:matrix/matrix.dart';
import '../services/matrix_service.dart';
import '../services/storage_service.dart';

// ── Services ─────────────────────────────────────────────────

final matrixServiceProvider = Provider<MatrixService>((ref) {
  return MatrixService();
});

final storageServiceProvider = Provider<StorageService>((ref) {
  return StorageService();
});

// ── Auth state ───────────────────────────────────────────────

enum AuthStatus { unknown, unauthenticated, authenticated }

class AuthNotifier extends Notifier<AuthStatus> {
  late final MatrixService _matrix;

  @override
  AuthStatus build() {
    _matrix = ref.read(matrixServiceProvider);
    return AuthStatus.unknown;
  }

  Future<void> initialize() async {
    await _matrix.init();
    final sub = _matrix.client.onLoginStateChanged.stream.listen((loginState) {
      if (loginState == LoginState.loggedIn) {
        state = AuthStatus.authenticated;
      } else if (loginState == LoginState.loggedOut) {
        state = AuthStatus.unauthenticated;
      }
    });
    ref.onDispose(() => sub.cancel());

    if (_matrix.isLoggedIn) {
      state = AuthStatus.authenticated;
    } else {
      state = AuthStatus.unauthenticated;
    }
  }

  Future<void> login({
    required String homeserver,
    required String username,
    required String password,
  }) async {
    try {
      await _matrix.setHomeserver(homeserver);
    } catch (e) {
      throw Exception('Не удалось подключиться к серверу: $e');
    }
    try {
      await _matrix.login(username: username, password: password);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> register({
    required String homeserver,
    required String username,
    required String password,
  }) async {
    try {
      await _matrix.setHomeserver(homeserver);
    } catch (e) {
      throw Exception('Не удалось подключиться к серверу: $e');
    }
    await _matrix.register(username: username, password: password);
  }

  void setStatus(AuthStatus status) => state = status;

  Future<void> logout() async {
    await _matrix.logout();
    state = AuthStatus.unauthenticated;
  }
}

final authStatusProvider = NotifierProvider<AuthNotifier, AuthStatus>(
  AuthNotifier.new,
);

// ── Theme ────────────────────────────────────────────────────

class ThemeModeNotifier extends Notifier<ThemeMode> {
  late final StorageService _storage;

  @override
  ThemeMode build() {
    _storage = ref.read(storageServiceProvider);
    final mode = _storage.themeMode;
    return switch (mode) {
      1 => ThemeMode.light,
      2 => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    final value = switch (mode) {
      ThemeMode.light => 1,
      ThemeMode.dark => 2,
      ThemeMode.system => 0,
    };
    await _storage.setThemeMode(value);
  }
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

// ── Rooms ────────────────────────────────────────────────────

final roomListProvider = StreamProvider<List<Room>>((ref) {
  final matrix = ref.read(matrixServiceProvider);
  return matrix.onSync.map((_) => matrix.rooms..sort((a, b) {
    final aT = a.lastEvent?.originServerTs ?? DateTime(1970);
    final bT = b.lastEvent?.originServerTs ?? DateTime(1970);
    return bT.compareTo(aT);
  }));
});

class ActiveRoomIdNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void set(String? id) => state = id;
}

final activeRoomIdProvider = NotifierProvider<ActiveRoomIdNotifier, String?>(
  ActiveRoomIdNotifier.new,
);

final activeRoomProvider = Provider<Room?>((ref) {
  final roomId = ref.watch(activeRoomIdProvider);
  if (roomId == null) return null;
  final matrix = ref.read(matrixServiceProvider);
  return matrix.getRoom(roomId);
});

// ── Sync status ──────────────────────────────────────────────

final syncStatusProvider = StreamProvider<SyncStatusUpdate>((ref) {
  final matrix = ref.read(matrixServiceProvider);
  return matrix.onSyncStatus;
});

// ── Connectivity ─────────────────────────────────────────────

class ConnectivityNotifier extends Notifier<bool> {
  @override
  bool build() => true;

  void set(bool value) => state = value;
}

final isConnectedProvider = NotifierProvider<ConnectivityNotifier, bool>(
  ConnectivityNotifier.new,
);

// ── Onboarding ───────────────────────────────────────────────

class OnboardingNotifier extends Notifier<bool> {
  @override
  bool build() {
    final storage = ref.read(storageServiceProvider);
    return storage.onboardingDone;
  }

  void set(bool value) => state = value;
}

final onboardingDoneProvider = NotifierProvider<OnboardingNotifier, bool>(
  OnboardingNotifier.new,
);
