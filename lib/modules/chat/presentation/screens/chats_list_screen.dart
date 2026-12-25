import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../app/router/route_names.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/providers/auth_session_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/chats_filter_scope.dart';
import '../../../../core/widgets/market_underline_tabs.dart';
import '../../data/conversations_repository.dart';
import '../../data/messages_repository.dart';
import '../../domain/conversation_model.dart';
import '../../providers/chat_provider.dart';

class ChatsListScreen extends StatefulWidget {
  const ChatsListScreen({super.key});

  @override
  State<ChatsListScreen> createState() => ChatsListScreenState();
}

class ChatsListScreenState extends State<ChatsListScreen> {
  int _tabIndex = 0;
  final _search = TextEditingController();
  ChatProvider? _chatProvider;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initChatProvider();
    });
  }

  void _initChatProvider() {
    final auth = context.read<AuthSessionProvider>();
    final userId = auth.session?.user.id;
    if (userId == null) {
      setState(() {
        _errorMessage = 'Not logged in';
      });
      return;
    }

    _chatProvider = ChatProvider(
      userId: userId,
      conversationsRepo: const ConversationsRepository(),
      messagesRepo: const MessagesRepository(),
    );
    setState(() {});
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  String get _categoryKey => switch (_tabIndex) {
        0 => 'all',
        1 => 'buying',
        2 => 'selling',
        _ => 'renting',
      };

  List<Conversation> _getFilteredConversations() {
    if (_chatProvider == null) return [];
    
    final filter = ChatsFilterScope.maybeOf(context);
    final auth = context.read<AuthSessionProvider>();
    final userId = auth.session?.user.id;
    if (userId == null) return [];

    var list = _chatProvider!.conversations;
    
    // Filter by category
    if (_categoryKey != 'all') {
      list = list.where((c) => c.categoryForUser(userId) == _categoryKey).toList();
    }
    
    // Filter by unread
    if (filter?.unreadOnly == true) {
      list = list.where((c) => c.unreadCount > 0).toList();
    }
    
    // Filter by search
    final q = _search.text.trim().toLowerCase();
    if (q.isNotEmpty) {
      list = list.where((c) {
        final nameMatch = c.displayName.toLowerCase().contains(q);
        final listingMatch = c.listingTitle?.toLowerCase().contains(q) ?? false;
        return nameMatch || listingMatch;
      }).toList();
    }
    
    return list;
  }

  Future<void> _refresh() async {
    if (_chatProvider != null) {
      await _chatProvider!.refreshConversations();
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: AppColors.textSecondary),
            const SizedBox(height: 16),
            Text(_errorMessage!, style: const TextStyle(color: AppColors.textSecondary)),
          ],
        ),
      );
    }

    if (_chatProvider == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return ListenableBuilder(
      listenable: _chatProvider!,
      builder: (context, _) {
        final conversations = _getFilteredConversations();
        final isLoading = _chatProvider!.loading;

        return SafeArea(
          top: false,
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              MarketUnderlineTabs(
                navyBackground: true,
                selectedIndex: _tabIndex,
                onSelected: (i) => setState(() => _tabIndex = i),
                tabs: const [
                  MarketTabItem(label: 'All'),
                  MarketTabItem(label: 'Buying'),
                  MarketTabItem(label: 'Selling'),
                  MarketTabItem(label: 'Renting'),
                ],
              ),
              if (isLoading && conversations.isEmpty)
                const Expanded(
                  child: Center(child: CircularProgressIndicator()),
                )
              else
                Expanded(
                  child: conversations.isEmpty
                      ? _EmptyChats(onExplore: () => context.go(RouteNames.home))
                      : RefreshIndicator(
                          onRefresh: _refresh,
                          child: ListView(
                            padding: const EdgeInsets.only(bottom: AppSpacing.shellBottomInset),
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(AppSpacing.margin),
                                child: TextField(
                                  controller: _search,
                                  onChanged: (_) => setState(() {}),
                                  decoration: const InputDecoration(
                                    hintText: 'Search buyers, dealers or machinery...',
                                    prefixIcon: Icon(Icons.search),
                                  ),
                                ),
                              ),
                              ...conversations.map(
                                (c) => _ChatRow(
                                  conversation: c,
                                  onTap: () => context.push(RouteNames.chatThread, extra: c),
                                ),
                              ),
                            ],
                          ),
                        ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _EmptyChats extends StatelessWidget {
  const _EmptyChats({required this.onExplore});
  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.margin),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                Icon(Icons.chat_bubble_outline, size: 100, color: AppColors.textSecondary.withValues(alpha: 0.25)),
                const Icon(Icons.chat, size: 72, color: AppColors.actionBlue),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            const Text('No Messages, yet', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            const Text(
              'You’ll find all your messages right here. Get started.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppButton(label: 'Start exploring', onPressed: onExplore),
          ],
        ),
      ),
    );
  }
}

class _ChatRow extends StatelessWidget {
  const _ChatRow({required this.conversation, required this.onTap});
  final Conversation conversation;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: CircleAvatar(
        backgroundColor: AppColors.actionBlue,
        child: Text(conversation.initials, style: const TextStyle(color: AppColors.white, fontWeight: FontWeight.w600)),
      ),
      title: Row(
        children: [
          Expanded(
            child: Text(conversation.displayName, style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
          if (conversation.otherParticipantVerified)
            const Padding(
              padding: EdgeInsets.only(left: 4),
              child: Icon(Icons.verified, size: 16, color: AppColors.actionBlue),
            ),
        ],
      ),
      subtitle: Text(
        conversation.lastMessage ?? 'No messages yet',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: conversation.unreadCount > 0 ? AppColors.textPrimary : AppColors.textSecondary,
          fontWeight: conversation.unreadCount > 0 ? FontWeight.w600 : FontWeight.normal,
        ),
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(conversation.timeLabel, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
          if (conversation.unreadCount > 0)
            Container(
              margin: const EdgeInsets.only(top: 4),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(color: AppColors.actionBlue, borderRadius: BorderRadius.circular(10)),
              child: Text('${conversation.unreadCount}', style: const TextStyle(color: AppColors.white, fontSize: 11)),
            ),
        ],
      ),
    );
  }
}