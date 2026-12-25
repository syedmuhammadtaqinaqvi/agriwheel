import 'package:flutter/foundation.dart';

@immutable
class Conversation {
  const Conversation({
    required this.id,
    required this.listingId,
    required this.buyerId,
    required this.sellerId,
    required this.createdAt,
    this.lastMessage,
    this.lastMessageAt,
    this.updatedAt,
    this.unreadCount = 0,
    this.listingTitle,
    this.listingPrice,
    this.listingImageUrl,
    this.otherParticipantName,
    this.otherParticipantAvatar,
    this.otherParticipantVerified = false,
    this.otherParticipantDealer = false,
    this.otherParticipantOnline = false,
  });

  final String id;
  final String listingId;
  final String buyerId;
  final String sellerId;
  final DateTime createdAt;
  final String? lastMessage;
  final DateTime? lastMessageAt;
  final DateTime? updatedAt;
  final int unreadCount;

  // Listing details
  final String? listingTitle;
  final num? listingPrice;
  final String? listingImageUrl;

  // Other participant details
  final String? otherParticipantName;
  final String? otherParticipantAvatar;
  final bool otherParticipantVerified;
  final bool otherParticipantDealer;
  final bool otherParticipantOnline;

  String get displayName => otherParticipantName ?? 'Unknown User';
  
  String get initials {
    if (otherParticipantName == null || otherParticipantName!.isEmpty) return 'U';
    final parts = otherParticipantName!.split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return otherParticipantName![0].toUpperCase();
  }

  String get timeLabel {
    if (lastMessageAt == null) return '';
    final now = DateTime.now();
    final diff = now.difference(lastMessageAt!);
    
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inHours < 1) return '${diff.inMinutes}m ago';
    if (diff.inDays < 1) {
      final hour = lastMessageAt!.hour;
      final minute = lastMessageAt!.minute.toString().padLeft(2, '0');
      final period = hour >= 12 ? 'PM' : 'AM';
      final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
      return '$displayHour:$minute $period';
    }
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays} days ago';
    return '${lastMessageAt!.day}/${lastMessageAt!.month}/${lastMessageAt!.year}';
  }

  /// Category based on current user's role in the conversation
  String categoryForUser(String currentUserId) {
    if (buyerId == currentUserId) return 'buying';
    if (sellerId == currentUserId) return 'selling';
    return 'unknown';
  }

  factory Conversation.fromMap(Map<String, dynamic> map, {String? currentUserId}) {
    final buyerId = map['buyer_id'] as String;
    final sellerId = map['seller_id'] as String;
    final isCurrentUserBuyer = currentUserId == buyerId;
    final otherParticipantId = isCurrentUserBuyer ? sellerId : buyerId;

    // Try to get other participant details from joined profile data
    final otherProfile = map['other_profile'] as Map<String, dynamic>?;
    final listing = map['listing'] as Map<String, dynamic>?;

    return Conversation(
      id: map['id'] as String,
      listingId: map['listing_id'] as String,
      buyerId: buyerId,
      sellerId: sellerId,
      createdAt: DateTime.parse(map['created_at'] as String),
      lastMessage: map['last_message'] as String?,
      lastMessageAt: map['last_message_at'] != null ? DateTime.parse(map['last_message_at'] as String) : null,
      updatedAt: map['updated_at'] != null ? DateTime.parse(map['updated_at'] as String) : null,
      unreadCount: map['unread_count'] as int? ?? 0,
      listingTitle: listing?['title'] as String?,
      listingPrice: listing?['price'] as num?,
      listingImageUrl: listing?['image_urls'] is List && (listing!['image_urls'] as List).isNotEmpty
          ? (listing['image_urls'] as List).first as String?
          : null,
      otherParticipantName: otherProfile?['full_name'] as String?,
      otherParticipantAvatar: otherProfile?['avatar_url'] as String?,
      otherParticipantVerified: otherProfile?['is_verified'] as bool? ?? false,
      otherParticipantDealer: otherProfile?['role'] == 'seller',
      otherParticipantOnline: false, // TODO: Implement presence tracking
    );
  }

  Conversation copyWith({
    String? lastMessage,
    DateTime? lastMessageAt,
    int? unreadCount,
    bool? otherParticipantOnline,
  }) {
    return Conversation(
      id: id,
      listingId: listingId,
      buyerId: buyerId,
      sellerId: sellerId,
      createdAt: createdAt,
      lastMessage: lastMessage ?? this.lastMessage,
      lastMessageAt: lastMessageAt ?? this.lastMessageAt,
      updatedAt: updatedAt,
      unreadCount: unreadCount ?? this.unreadCount,
      listingTitle: listingTitle,
      listingPrice: listingPrice,
      listingImageUrl: listingImageUrl,
      otherParticipantName: otherParticipantName,
      otherParticipantAvatar: otherParticipantAvatar,
      otherParticipantVerified: otherParticipantVerified,
      otherParticipantDealer: otherParticipantDealer,
      otherParticipantOnline: otherParticipantOnline ?? this.otherParticipantOnline,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Conversation && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
