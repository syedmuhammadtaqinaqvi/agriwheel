import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/supabase/supabase_client.dart';
import '../domain/message_model.dart';

class MessagesRepository {
  const MessagesRepository();

  /// Fetch messages for a conversation (paginated)
  Future<List<Message>> fetchMessages({
    required String conversationId,
    int limit = 50,
    int offset = 0,
  }) async {
    try {
      final data = await supabase
          .from('messages')
          .select()
          .eq('conversation_id', conversationId)
          .order('created_at', ascending: false)
          .range(offset, offset + limit - 1);

      return data.map<Message>((row) => Message.fromMap(Map<String, dynamic>.from(row))).toList().reversed.toList();
    } catch (e) {
      debugPrint('Error fetching messages: $e');
      rethrow;
    }
  }

  /// Send a new message
  Future<Message> sendMessage({
    required String conversationId,
    required String senderId,
    required String text,
  }) async {
    try {
      final data = await supabase
          .from('messages')
          .insert({
            'conversation_id': conversationId,
            'sender_id': senderId,
            'text': text,
          })
          .select()
          .single();

      return Message.fromMap(Map<String, dynamic>.from(data));
    } catch (e) {
      debugPrint('Error sending message: $e');
      rethrow;
    }
  }

  /// Subscribe to new messages in a conversation (real-time)
  RealtimeChannel subscribeToMessages({
    required String conversationId,
    required void Function(Message message) onMessage,
    required void Function(String messageId) onMessageUpdated,
  }) {
    final channel = supabase.channel('messages:$conversationId');

    channel
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'messages',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'conversation_id',
            value: conversationId,
          ),
          callback: (payload) {
            try {
              final message = Message.fromMap(payload.newRecord);
              onMessage(message);
            } catch (e) {
              debugPrint('Error processing new message: $e');
            }
          },
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.update,
          schema: 'public',
          table: 'messages',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'conversation_id',
            value: conversationId,
          ),
          callback: (payload) {
            try {
              final messageId = payload.newRecord['id'] as String;
              onMessageUpdated(messageId);
            } catch (e) {
              debugPrint('Error processing message update: $e');
            }
          },
        )
        .subscribe();

    return channel;
  }

  /// Update message delivery status
  Future<void> markAsDelivered(String messageId) async {
    try {
      await supabase.from('messages').update({
        'delivered_at': DateTime.now().toIso8601String(),
      }).eq('id', messageId);
    } catch (e) {
      debugPrint('Error marking message as delivered: $e');
    }
  }

  /// Update message read status
  Future<void> markAsRead(String messageId) async {
    try {
      await supabase.from('messages').update({
        'read_at': DateTime.now().toIso8601String(),
      }).eq('id', messageId);
    } catch (e) {
      debugPrint('Error marking message as read: $e');
    }
  }

  /// Delete a message
  Future<void> deleteMessage(String messageId) async {
    try {
      await supabase.from('messages').delete().eq('id', messageId);
    } catch (e) {
      debugPrint('Error deleting message: $e');
      rethrow;
    }
  }

  /// Mark all unread messages in a conversation as delivered for the other user
  Future<void> markConversationMessagesDelivered(String conversationId, String otherUserId) async {
    try {
      await supabase.from('messages').update({
        'delivered_at': DateTime.now().toIso8601String(),
      }).eq('conversation_id', conversationId).eq('sender_id', otherUserId).isFilter('delivered_at', null);
    } catch (e) {
      debugPrint('Error marking messages as delivered: $e');
    }
  }

  /// Unsubscribe from real-time channel
  Future<void> unsubscribe(RealtimeChannel channel) async {
    await supabase.removeChannel(channel);
  }
}
