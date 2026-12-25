import 'package:flutter/foundation.dart';

import '../../../core/supabase/supabase_client.dart';
import '../domain/conversation_model.dart';

class ConversationsRepository {
  const ConversationsRepository();

  /// Fetch all conversations for the current user with participant and listing details
  Future<List<Conversation>> fetchUserConversations(String userId) async {
    try {
      // Check if any conversations exist first
      final checkData = await supabase
          .from('conversations')
          .select('id')
          .or('buyer_id.eq.$userId,seller_id.eq.$userId')
          .limit(1);

      if (checkData.isEmpty) {
        debugPrint('No conversations found for user: $userId');
        return [];
      }

      // Fetch with full details
      final data = await supabase
          .from('conversations')
          .select('''
            *,
            listing:listings!inner(id, title, price, image_urls),
            buyer_profile:profiles!conversations_buyer_id_fkey(id, full_name, avatar_url, is_verified, role),
            seller_profile:profiles!conversations_seller_id_fkey(id, full_name, shop_name, avatar_url, is_verified, role)
          ''')
          .or('buyer_id.eq.$userId,seller_id.eq.$userId')
          .order('created_at', ascending: false)
          .limit(100);

      debugPrint('Found ${data.length} conversations');

      return data.map<Conversation>((row) {
        final map = Map<String, dynamic>.from(row);
        final buyerId = map['buyer_id'] as String;
        final isCurrentUserBuyer = userId == buyerId;
        final otherProfile = isCurrentUserBuyer ? map['seller_profile'] : map['buyer_profile'];
        
        return Conversation.fromMap({
          ...map,
          'other_profile': otherProfile,
          'unread_count': 0,
        }, currentUserId: userId);
      }).toList();
    } catch (e) {
      debugPrint('❌ Error fetching conversations: $e');
      return [];
    }
  }

  /// Get unread count for each conversation
  Future<Map<String, int>> fetchUnreadCounts(String userId) async {
    try {
      final data = await supabase.rpc('get_unread_counts_by_conversation', params: {
        'user_uuid': userId,
      }) as List<dynamic>;

      return Map.fromEntries(
        data.map((row) => MapEntry(
          row['conversation_id'] as String,
          row['count'] as int,
        )),
      );
    } catch (e) {
      debugPrint('Error fetching unread counts: $e');
      return {};
    }
  }

  /// Get or create a conversation for a listing between buyer and seller
  Future<Conversation> getOrCreateConversation({
    required String listingId,
    required String buyerId,
    required String sellerId,
  }) async {
    try {
      debugPrint('🔍 Looking for conversation: listing=$listingId, buyer=$buyerId, seller=$sellerId');

      // First, try to find existing conversation
      final existing = await supabase
          .from('conversations')
          .select('''
            *,
            listing:listings!inner(id, title, price, image_urls),
            buyer_profile:profiles!conversations_buyer_id_fkey(id, full_name, avatar_url, is_verified, role),
            seller_profile:profiles!conversations_seller_id_fkey(id, full_name, shop_name, avatar_url, is_verified, role)
          ''')
          .eq('listing_id', listingId)
          .eq('buyer_id', buyerId)
          .maybeSingle();

      if (existing != null) {
        debugPrint('✅ Found existing conversation');
        final map = Map<String, dynamic>.from(existing);
        final otherProfile = map['seller_profile'];
        return Conversation.fromMap({
          ...map,
          'other_profile': otherProfile,
          'unread_count': 0,
        }, currentUserId: buyerId);
      }

      // Create new conversation
      debugPrint('➕ Creating new conversation');
      final newConversation = await supabase
          .from('conversations')
          .insert({
            'listing_id': listingId,
            'buyer_id': buyerId,
            'seller_id': sellerId,
          })
          .select('''
            *,
            listing:listings!inner(id, title, price, image_urls),
            buyer_profile:profiles!conversations_buyer_id_fkey(id, full_name, avatar_url, is_verified, role),
            seller_profile:profiles!conversations_seller_id_fkey(id, full_name, shop_name, avatar_url, is_verified, role)
          ''')
          .single();

      debugPrint('✅ Created new conversation');
      final map = Map<String, dynamic>.from(newConversation);
      final otherProfile = map['seller_profile'];
      return Conversation.fromMap({
        ...map,
        'other_profile': otherProfile,
        'unread_count': 0,
      }, currentUserId: buyerId);
    } catch (e) {
      debugPrint('❌ Error getting/creating conversation: $e');
      rethrow;
    }
  }

  /// Get a single conversation by ID
  Future<Conversation?> getConversationById(String conversationId, String currentUserId) async {
    try {
      final data = await supabase
          .from('conversations')
          .select('''
            *,
            listing:listings!inner(id, title, price, image_urls),
            buyer_profile:profiles!conversations_buyer_id_fkey(id, full_name, avatar_url, is_verified, role),
            seller_profile:profiles!conversations_seller_id_fkey(id, full_name, shop_name, avatar_url, is_verified, role)
          ''')
          .eq('id', conversationId)
          .maybeSingle();

      if (data == null) return null;

      final map = Map<String, dynamic>.from(data);
      final buyerId = map['buyer_id'] as String;
      final isCurrentUserBuyer = currentUserId == buyerId;
      final otherProfile = isCurrentUserBuyer ? map['seller_profile'] : map['buyer_profile'];

      return Conversation.fromMap({
        ...map,
        'other_profile': otherProfile,
        'unread_count': 0,
      }, currentUserId: currentUserId);
    } catch (e) {
      debugPrint('Error fetching conversation: $e');
      return null;
    }
  }

  /// Delete a conversation (soft delete by removing messages)
  Future<void> deleteConversation(String conversationId) async {
    try {
      await supabase.from('conversations').delete().eq('id', conversationId);
    } catch (e) {
      debugPrint('Error deleting conversation: $e');
      rethrow;
    }
  }

  /// Mark all messages in a conversation as read
  Future<void> markConversationAsRead(String conversationId, String userId) async {
    try {
      await supabase.rpc('mark_conversation_read', params: {
        'conv_id': conversationId,
        'user_uuid': userId,
      });
    } catch (e) {
      debugPrint('Error marking conversation as read: $e');
      // Don't throw - this is not critical
    }
  }

  /// Get total unread count across all conversations
  Future<int> getTotalUnreadCount(String userId) async {
    try {
      final result = await supabase.rpc('get_unread_count', params: {
        'user_uuid': userId,
      }) as int;
      return result;
    } catch (e) {
      debugPrint('Error fetching total unread count: $e');
      return 0;
    }
  }
}
