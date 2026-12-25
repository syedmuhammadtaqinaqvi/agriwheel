import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/conversations_repository.dart';
import '../data/messages_repository.dart';
import '../domain/conversation_model.dart';
import '../domain/message_model.dart';

class ChatProvider extends ChangeNotifier {
  ChatProvider({
    required this.userId,
    required this.conversationsRepo,
    required this.messagesRepo,
  }) {
    _init();
  }

  final String userId;
  final ConversationsRepository conversationsRepo;
  final MessagesRepository messagesRepo;

  List<Conversation> _conversations = [];
  bool _loading = false;
  int _totalUnreadCount = 0;

  List<Conversation> get conversations => _conversations;
  bool get loading => _loading;
  int get totalUnreadCount => _totalUnreadCount;

  Future<void> _init() async {
    try {
      // Add timeout to prevent infinite loading
      await refreshConversations().timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          debugPrint('⚠️ Chat initialization timed out - continuing anyway');
          _loading = false;
          notifyListeners();
        },
      );
    } catch (e) {
      debugPrint('❌ Error initializing chat: $e');
      _loading = false;
      notifyListeners();
    }
  }

  /// Refresh all conversations
  Future<void> refreshConversations() async {
    _loading = true;
    notifyListeners();

    try {
      _conversations = await conversationsRepo.fetchUserConversations(userId);
      
      // Try to fetch unread counts (optional - may fail if migration not applied)
      try {
        final unreadCounts = await conversationsRepo.fetchUnreadCounts(userId);
        _conversations = _conversations.map((conv) {
          final count = unreadCounts[conv.id] ?? 0;
          return conv.copyWith(unreadCount: count);
        }).toList();

        _totalUnreadCount = await conversationsRepo.getTotalUnreadCount(userId);
      } catch (e) {
        debugPrint('⚠️ Could not fetch unread counts (migration may not be applied yet): $e');
        // Continue without unread counts - not critical
      }
    } catch (e) {
      debugPrint('❌ Error refreshing conversations: $e');
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// Get or create a conversation
  Future<Conversation?> getOrCreateConversation({
    required String listingId,
    required String buyerId,
    required String sellerId,
  }) async {
    try {
      final conversation = await conversationsRepo.getOrCreateConversation(
        listingId: listingId,
        buyerId: buyerId,
        sellerId: sellerId,
      );

      // Add to list if not already present
      final index = _conversations.indexWhere((c) => c.id == conversation.id);
      if (index == -1) {
        _conversations.insert(0, conversation);
        notifyListeners();
      }

      return conversation;
    } catch (e) {
      debugPrint('Error getting/creating conversation: $e');
      return null;
    }
  }

  /// Mark conversation as read
  Future<void> markConversationAsRead(String conversationId) async {
    try {
      await conversationsRepo.markConversationAsRead(conversationId, userId);
      
      // Update local state
      final index = _conversations.indexWhere((c) => c.id == conversationId);
      if (index != -1) {
        final conv = _conversations[index];
        _totalUnreadCount -= conv.unreadCount;
        _conversations[index] = conv.copyWith(unreadCount: 0);
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error marking conversation as read: $e');
    }
  }

  /// Update conversation when new message arrives
  void updateConversationWithMessage(String conversationId, Message message) {
    final index = _conversations.indexWhere((c) => c.id == conversationId);
    if (index != -1) {
      final conv = _conversations[index];
      final isFromOther = message.senderId != userId;
      
      _conversations[index] = conv.copyWith(
        lastMessage: message.text,
        lastMessageAt: message.createdAt,
        unreadCount: isFromOther ? conv.unreadCount + 1 : conv.unreadCount,
      );

      if (isFromOther) {
        _totalUnreadCount++;
      }

      // Move to top of list
      final updated = _conversations.removeAt(index);
      _conversations.insert(0, updated);
      
      notifyListeners();
    }
  }

  /// Delete conversation
  Future<void> deleteConversation(String conversationId) async {
    try {
      await conversationsRepo.deleteConversation(conversationId);
      
      final index = _conversations.indexWhere((c) => c.id == conversationId);
      if (index != -1) {
        final conv = _conversations[index];
        _totalUnreadCount -= conv.unreadCount;
        _conversations.removeAt(index);
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error deleting conversation: $e');
      rethrow;
    }
  }
}
