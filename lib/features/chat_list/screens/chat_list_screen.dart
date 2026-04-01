import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:matrix/matrix.dart';
import '../../../core/widgets/nexus_empty_state.dart';
import '../../../core/widgets/nexus_loading.dart';
import '../../../core/widgets/connection_banner.dart';
import '../../../providers/providers.dart';
import '../../../services/matrix_service.dart';
import '../widgets/room_list_tile.dart';
import '../widgets/chat_list_header.dart';

class ChatListScreen extends ConsumerStatefulWidget {
  const ChatListScreen({super.key});

  @override
  ConsumerState<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends ConsumerState<ChatListScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final TabController _tabController;
  String _searchQuery = '';
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _tabController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Force UI refresh on resume
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final matrix = ref.read(matrixServiceProvider);
    final roomsAsync = ref.watch(roomListProvider);
    final syncStatus = ref.watch(syncStatusProvider);

    final isSyncing = syncStatus.whenOrNull(
          data: (s) => s.status == SyncStatus.processing,
        ) ??
        false;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Connection banner
            ConnectionBanner(
              isConnected: ref.watch(isConnectedProvider),
              isSyncing: isSyncing,
            ),

            // Header
            ChatListHeader(
              isSearching: _isSearching,
              onSearchChanged: (q) => setState(() => _searchQuery = q),
              onSearchToggle: () => setState(() {
                _isSearching = !_isSearching;
                if (!_isSearching) _searchQuery = '';
              }),
              onSearchTap: () => context.push('/search'),
            ),

            // Tabs
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TabBar(
                controller: _tabController,
                tabs: const [
                  Tab(text: 'Все'),
                  Tab(text: 'Личные'),
                  Tab(text: 'Группы'),
                ],
              ),
            ),

            // Room list
            Expanded(
              child: roomsAsync.when(
                loading: () => const NexusLoading(message: 'Загрузка чатов...'),
                error: (e, _) => _buildInitialRoomList(matrix),
                data: (rooms) {
                  return TabBarView(
                    controller: _tabController,
                    children: [
                      _RoomList(
                        rooms: _filterRooms(rooms, null),
                        searchQuery: _searchQuery,
                      ),
                      _RoomList(
                        rooms: _filterRooms(rooms, true),
                        searchQuery: _searchQuery,
                      ),
                      _RoomList(
                        rooms: _filterRooms(rooms, false),
                        searchQuery: _searchQuery,
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/create-room'),
        child: const Icon(Icons.edit_rounded),
      ),
    );
  }

  Widget _buildInitialRoomList(MatrixService matrix) {
    if (!matrix.isLoggedIn) {
      return const NexusLoading(message: 'Подключение...');
    }
    final rooms = matrix.rooms
      ..sort((a, b) {
        final aT = a.lastEvent?.originServerTs ?? DateTime(1970);
        final bT = b.lastEvent?.originServerTs ?? DateTime(1970);
        return bT.compareTo(aT);
      });
    if (rooms.isEmpty) {
      return const NexusEmptyState(
        icon: Icons.chat_bubble_outline_rounded,
        title: 'Пока нет диалогов',
        subtitle: 'Начните новый чат или присоединитесь к комнате',
      );
    }
    return TabBarView(
      controller: _tabController,
      children: [
        _RoomList(rooms: _filterRooms(rooms, null), searchQuery: _searchQuery),
        _RoomList(rooms: _filterRooms(rooms, true), searchQuery: _searchQuery),
        _RoomList(rooms: _filterRooms(rooms, false), searchQuery: _searchQuery),
      ],
    );
  }

  List<Room> _filterRooms(List<Room> rooms, bool? directOnly) {
    var filtered = rooms.where((r) => !r.isSpace).toList();
    if (directOnly == true) {
      filtered = filtered.where((r) => r.isDirectChat).toList();
    } else if (directOnly == false) {
      filtered = filtered.where((r) => !r.isDirectChat).toList();
    }
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      filtered = filtered.where((r) {
        return (r.getLocalizedDisplayname().toLowerCase().contains(q));
      }).toList();
    }
    return filtered;
  }
}

class _RoomList extends StatelessWidget {
  final List<Room> rooms;
  final String searchQuery;

  const _RoomList({required this.rooms, required this.searchQuery});

  @override
  Widget build(BuildContext context) {
    if (rooms.isEmpty) {
      if (searchQuery.isNotEmpty) {
        return const NexusEmptyState(
          icon: Icons.search_off_rounded,
          title: 'Ничего не найдено',
          subtitle: 'Попробуйте другой запрос',
        );
      }
      return const NexusEmptyState(
        icon: Icons.chat_bubble_outline_rounded,
        title: 'Нет диалогов',
        subtitle: 'Начните новый чат',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 4),
      itemCount: rooms.length,
      itemBuilder: (context, index) {
        return RoomListTile(room: rooms[index]);
      },
    );
  }
}
