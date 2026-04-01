import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:matrix/matrix.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/extensions/build_context_ext.dart';
import '../../../core/widgets/nexus_avatar.dart';
import '../../../providers/providers.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _searchController = TextEditingController();
  final _focusNode = FocusNode();
  String _query = '';
  bool _isSearching = false;

  // Results
  List<dynamic> _roomResults = [];
  List<dynamic> _messageResults = [];
  List<dynamic> _userResults = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _focusNode.requestFocus();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(108),
        child: SafeArea(
          child: Column(
            children: [
              // Search bar
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_rounded),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    Expanded(
                      child: Container(
                        height: 44,
                        decoration: BoxDecoration(
                          color: context.cardColor,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: context.borderColor,
                            width: 0.5,
                          ),
                        ),
                        child: TextField(
                          controller: _searchController,
                          focusNode: _focusNode,
                          onChanged: (v) {
                            setState(() => _query = v);
                            if (v.length >= 2) _performSearch(v);
                          },
                          decoration: InputDecoration(
                            hintText: 'Поиск комнат, сообщений, людей...',
                            hintStyle: NexusTypography.bodyMedium.copyWith(
                              color: context.textTertiary,
                            ),
                            prefixIcon: Icon(Icons.search_rounded,
                                color: context.textTertiary, size: 22),
                            suffixIcon: _query.isNotEmpty
                                ? IconButton(
                                    icon: Icon(Icons.clear_rounded,
                                        color: context.textTertiary, size: 20),
                                    onPressed: () {
                                      _searchController.clear();
                                      setState(() {
                                        _query = '';
                                        _roomResults = [];
                                        _messageResults = [];
                                        _userResults = [];
                                      });
                                    },
                                  )
                                : null,
                            border: InputBorder.none,
                            contentPadding:
                                const EdgeInsets.symmetric(vertical: 12),
                          ),
                          style: NexusTypography.bodyMedium,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              // Tab bar
              TabBar(
                controller: _tabController,
                tabs: [
                  Tab(text: 'Комнаты (${_roomResults.length})'),
                  Tab(text: 'Сообщения (${_messageResults.length})'),
                  Tab(text: 'Люди (${_userResults.length})'),
                ],
              ),
            ],
          ),
        ),
      ),
      body: _query.isEmpty
          ? _buildEmptyState(context)
          : _isSearching
              ? const Center(child: CircularProgressIndicator())
              : TabBarView(
                  controller: _tabController,
                  children: [
                    _buildRoomResults(context),
                    _buildMessageResults(context),
                    _buildUserResults(context),
                  ],
                ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.search_rounded,
              size: 64, color: context.textTertiary.withAlpha(60)),
          const SizedBox(height: 16),
          Text(
            'Ищите что угодно',
            style: NexusTypography.titleMedium.copyWith(
              color: context.textTertiary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Найдите комнаты, сообщения или людей',
            style: NexusTypography.bodySmall.copyWith(
              color: context.textTertiary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoomResults(BuildContext context) {
    final matrix = ref.read(matrixServiceProvider);
    final lowerQuery = _query.toLowerCase();
    final rooms = matrix.client.rooms.where((room) {
      return room.getLocalizedDisplayname().toLowerCase().contains(lowerQuery) ||
          room.topic.toLowerCase().contains(lowerQuery);
    }).toList();

    if (rooms.isEmpty) {
      return _noResults('Комнаты не найдены');
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: rooms.length,
      itemBuilder: (context, index) {
        final room = rooms[index];
        return ListTile(
          leading: NexusAvatar(
            uri: room.avatar
                ?.getThumbnail(matrix.client, width: 48, height: 48)
                .toString(),
            name: room.getLocalizedDisplayname(),
            size: 44,
          ),
          title: Text(
            room.getLocalizedDisplayname(),
            style: NexusTypography.bodyMedium.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          subtitle: room.topic.isNotEmpty
              ? Text(
                  room.topic,
                  style: NexusTypography.bodySmall.copyWith(
                    color: context.textTertiary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                )
              : Text(
                  '${room.summary.mJoinedMemberCount ?? 0} участник(ов)',
                  style: NexusTypography.bodySmall.copyWith(
                    color: context.textTertiary,
                  ),
                ),
          trailing: Icon(Icons.chevron_right_rounded,
              color: context.textTertiary, size: 20),
          onTap: () => context.push('/chat/${room.id}'),
        );
      },
    );
  }

  Widget _buildMessageResults(BuildContext context) {
    // Server-side search requires implementation
    return _noResults(_query.length < 3
        ? 'Введите минимум 3 символа'
        : 'Поиск сообщений скоро будет доступен');
  }

  Widget _buildUserResults(BuildContext context) {
    if (_userResults.isEmpty && _query.length >= 3) {
      return _noResults('Пользователи не найдены');
    }
    if (_query.length < 3) {
      return _noResults('Введите минимум 3 символа для поиска');
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: _userResults.length,
      itemBuilder: (context, index) {
        final user = _userResults[index];
        return ListTile(
          leading: NexusAvatar(
            uri: user['avatar_url'],
            name: user['display_name'] ?? user['user_id'] ?? '',
            size: 44,
          ),
          title: Text(
            user['display_name'] ?? user['user_id'] ?? '',
            style: NexusTypography.bodyMedium.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          subtitle: Text(
            user['user_id'] ?? '',
            style: NexusTypography.bodySmall.copyWith(
              color: context.textTertiary,
            ),
          ),
          onTap: () {
            final uid = user['user_id'];
            if (uid != null) context.push('/user/$uid');
          },
        );
      },
    );
  }

  Widget _noResults(String message) {
    return Center(
      child: Text(
        message,
        style: NexusTypography.bodyMedium.copyWith(
          color: context.textTertiary,
        ),
      ),
    );
  }

  Future<void> _performSearch(String query) async {
    if (query.length < 2) return;
    setState(() => _isSearching = true);

    try {
      final matrix = ref.read(matrixServiceProvider);

      // Client-side room search
      final lowerQ = query.toLowerCase();
      _roomResults = matrix.client.rooms
          .where((r) =>
              r.getLocalizedDisplayname().toLowerCase().contains(lowerQ) ||
              r.topic.toLowerCase().contains(lowerQ))
          .toList();

      // User directory search
      if (query.length >= 3) {
        try {
          final result = await matrix.client.searchUserDirectory(query, limit: 20);
          _userResults = result.results
              .map((u) => {
                    'user_id': u.userId,
                    'display_name': u.displayName,
                    'avatar_url': u.avatarUrl?.toString(),
                  })
              .toList();
        } catch (_) {
          _userResults = [];
        }
      }
    } catch (_) {
    } finally {
      if (mounted) setState(() => _isSearching = false);
    }
  }
}
