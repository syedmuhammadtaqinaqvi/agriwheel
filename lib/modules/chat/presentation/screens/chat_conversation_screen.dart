import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../app/router/route_names.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/providers/auth_session_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/price_format.dart';
import '../../../../core/widgets/agri_network_image.dart';
import '../../../../core/widgets/agri_primary_app_bar.dart';
import '../../data/messages_repository.dart';
import '../../domain/conversation_model.dart';
import '../../domain/message_model.dart';

class ChatConversationScreen extends StatefulWidget {
  const ChatConversationScreen({super.key, required this.conversation});

  final Conversation conversation;

  @override
  State<ChatConversationScreen> createState() => _ChatConversationScreenState();
}

class _ChatConversationScreenState extends State<ChatConversationScreen> {
  final _input = TextEditingController();
  final _scrollController = ScrollController();
  final _messagesRepo = const MessagesRepository();
  
  List<Message> _messages = [];
  bool _loading = true;
  bool _sending = false;
  RealtimeChannel? _subscription;
  String? _currentUserId;

  @override
  void initState() {
    super.initState();
    _currentUserId = context.read<AuthSessionProvider>().session?.user.id;
    _loadMessages();
    _markAsRead();
  }

  Future<void> _loadMessages() async {
    setState(() => _loading = true);
    try {
      final messages = await _messagesRepo.fetchMessages(
        conversationId: widget.conversation.id,
        limit: 100,
      );
      setState(() {
        _messages = messages;
        _loading = false;
      });
      _scrollToBottom();
      _subscribeToMessages();
      _markMessagesAsDelivered();
    } catch (e) {
      debugPrint('Error loading messages: $e');
      setState(() => _loading = false);
    }
  }

  void _subscribeToMessages() {
    _subscription = _messagesRepo.subscribeToMessages(
      conversationId: widget.conversation.id,
      onMessage: (message) {
        if (message.senderId != _currentUserId) {
          setState(() {
            _messages.add(message);
          });
          _scrollToBottom();
          _markMessagesAsDelivered();
          _markAsRead();
        }
      },
      onMessageUpdated: (messageId) {
        // Reload messages to get updated status
        _loadMessages();
      },
    );
  }

  Future<void> _markMessagesAsDelivered() async {
    if (_currentUserId == null) return;
    try {
      await _messagesRepo.markConversationMessagesDelivered(
        widget.conversation.id,
        _getOtherParticipantId(),
      );
    } catch (e) {
      debugPrint('Error marking as delivered: $e');
    }
  }

  Future<void> _markAsRead() async {
    if (_currentUserId == null) return;
    try {
      // Mark all unread messages as read
      for (final message in _messages) {
        if (message.senderId != _currentUserId && !message.isRead) {
          await _messagesRepo.markAsRead(message.id);
        }
      }
    } catch (e) {
      debugPrint('Error marking as read: $e');
    }
  }

  String _getOtherParticipantId() {
    return widget.conversation.buyerId == _currentUserId
        ? widget.conversation.sellerId
        : widget.conversation.buyerId;
  }

  Future<void> _send([String? preset]) async {
    final text = (preset ?? _input.text).trim();
    if (text.isEmpty || _sending || _currentUserId == null) return;

    setState(() => _sending = true);
    _input.clear();

    try {
      final message = await _messagesRepo.sendMessage(
        conversationId: widget.conversation.id,
        senderId: _currentUserId!,
        text: text,
      );
      setState(() {
        _messages.add(message);
        _sending = false;
      });
      _scrollToBottom();
    } catch (e) {
      debugPrint('Error sending message: $e');
      setState(() => _sending = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to send message')),
        );
      }
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _deleteMessage(Message message) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Message'),
        content: const Text('Are you sure you want to delete this message?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await _messagesRepo.deleteMessage(message.id);
        setState(() {
          _messages.removeWhere((m) => m.id == message.id);
        });
      } catch (e) {
        debugPrint('Error deleting message: $e');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to delete message')),
          );
        }
      }
    }
  }

  @override
  void dispose() {
    _input.dispose();
    _scrollController.dispose();
    if (_subscription != null) {
      _messagesRepo.unsubscribe(_subscription!);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AgriPrimaryAppBar(
        showBack: true,
        onBack: () => context.pop(),
        trailingTitle: 'Chat',
      ),
      body: Column(
        children: [
          // Header with participant info
          Container(
            color: AppColors.primaryContainer,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.margin, vertical: AppSpacing.sm),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: Colors.white,
                  child: Text(
                    widget.conversation.initials,
                    style: const TextStyle(color: AppColors.brand, fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              widget.conversation.displayName,
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                            ),
                          ),
                          if (widget.conversation.otherParticipantVerified)
                            const Padding(
                              padding: EdgeInsets.only(left: 4),
                              child: Icon(Icons.verified, size: 16, color: AppColors.accent),
                            ),
                        ],
                      ),
                      Text(
                        widget.conversation.otherParticipantDealer ? 'Verified Dealer' : 'User',
                        style: const TextStyle(color: AppColors.accent, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.call, color: Colors.white),
                ),
              ],
            ),
          ),

          // Listing context card
          if (widget.conversation.listingTitle != null)
            Padding(
              padding: const EdgeInsets.all(AppSpacing.margin),
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: AppColors.surfaceLow,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: AgriNetworkImage(
                        imageUrl: widget.conversation.listingImageUrl ?? '',
                        width: 56,
                        height: 56,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.conversation.listingTitle ?? '',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (widget.conversation.listingPrice != null)
                            Text(
                              formatPakistanPrice(widget.conversation.listingPrice!),
                              style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.brand),
                            ),
                        ],
                      ),
                    ),
                    OutlinedButton(
                      onPressed: () {
                        context.push('${RouteNames.listingDetail}/${widget.conversation.listingId}');
                      },
                      child: const Text('View'),
                    ),
                  ],
                ),
              ),
            ),

          // Messages list
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _messages.isEmpty
                    ? const Center(
                        child: Padding(
                          padding: EdgeInsets.all(AppSpacing.margin),
                          child: Text(
                            'No messages yet. Start the conversation!',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: AppColors.textSecondary),
                          ),
                        ),
                      )
                    : ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.margin),
                        itemCount: _messages.length,
                        itemBuilder: (_, i) => _MessageBubble(
                          message: _messages[i],
                          isFromCurrentUser: _messages[i].senderId == _currentUserId,
                          onDelete: () => _deleteMessage(_messages[i]),
                        ),
                      ),
          ),

          // Quick actions
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.margin),
              children: [
                ActionChip(
                  label: const Text('Send Location'),
                  onPressed: () => _send('Can you share exact showroom location?'),
                ),
                ActionChip(
                  label: const Text('Final Cash Offer?'),
                  onPressed: () => _send('What is the final cash offer price?'),
                ),
                ActionChip(
                  label: const Text('Cold Start Video'),
                  onPressed: () => _send('Can you send a short cold start engine video?'),
                ),
              ],
            ),
          ),

          // Input field
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Row(
                children: [
                  IconButton(onPressed: () {}, icon: const Icon(Icons.attach_file)),
                  Expanded(
                    child: TextField(
                      controller: _input,
                      decoration: const InputDecoration(
                        hintText: 'Type your message...',
                        isDense: true,
                      ),
                      onSubmitted: (_) => _send(),
                      enabled: !_sending,
                    ),
                  ),
                  if (_sending)
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12),
                      child: SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  else
                    IconButton(
                      onPressed: () => _send(),
                      icon: const Icon(Icons.send),
                      style: IconButton.styleFrom(
                        backgroundColor: AppColors.brand,
                        foregroundColor: Colors.white,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({
    required this.message,
    required this.isFromCurrentUser,
    required this.onDelete,
  });

  final Message message;
  final bool isFromCurrentUser;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final align = isFromCurrentUser ? Alignment.centerRight : Alignment.centerLeft;
    final bg = isFromCurrentUser ? AppColors.brand : AppColors.surfaceLow;
    final fg = isFromCurrentUser ? Colors.white : AppColors.brand;

    return Align(
      alignment: align,
      child: GestureDetector(
        onLongPress: isFromCurrentUser ? onDelete : null,
        child: Container(
          constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.75),
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(16),
              topRight: const Radius.circular(16),
              bottomLeft: Radius.circular(isFromCurrentUser ? 16 : 4),
              bottomRight: Radius.circular(isFromCurrentUser ? 4 : 16),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                message.text,
                style: TextStyle(color: fg, height: 1.4),
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _formatTime(message.createdAt),
                    style: TextStyle(
                      fontSize: 10,
                      color: isFromCurrentUser ? Colors.white70 : AppColors.textSecondary,
                    ),
                  ),
                  if (isFromCurrentUser) ...[
                    const SizedBox(width: 4),
                    _StatusIcon(status: message.status),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatTime(DateTime time) {
    final hour = time.hour > 12 ? time.hour - 12 : (time.hour == 0 ? 12 : time.hour);
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $period';
  }
}

class _StatusIcon extends StatelessWidget {
  const _StatusIcon({required this.status});

  final MessageStatus status;

  @override
  Widget build(BuildContext context) {
    return switch (status) {
      MessageStatus.sending => const SizedBox(
          width: 10,
          height: 10,
          child: CircularProgressIndicator(
            strokeWidth: 1.5,
            valueColor: AlwaysStoppedAnimation<Color>(Colors.white70),
          ),
        ),
      MessageStatus.sent => const Icon(Icons.check, size: 14, color: Colors.white70),
      MessageStatus.delivered => const Icon(Icons.done_all, size: 14, color: Colors.white70),
      MessageStatus.read => const Icon(Icons.done_all, size: 14, color: AppColors.accent),
      MessageStatus.failed => const Icon(Icons.error_outline, size: 14, color: Colors.red),
    };
  }
}
