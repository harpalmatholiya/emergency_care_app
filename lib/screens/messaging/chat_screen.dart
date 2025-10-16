import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../features/messaging/providers/messaging_provider.dart';
import '../../features/messaging/providers/user_provider.dart';
import '../../features/messaging/models/message.dart';
import '../../features/messaging/models/user.dart';
import '../../services/notification_service.dart';
import '../../services/sync_service.dart';

class ChatScreen extends StatefulWidget {
  final User partner;

  const ChatScreen({
    super.key,
    required this.partner,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isSending = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _markMessagesAsRead();
      _scrollToBottom();
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _markMessagesAsRead() {
    final messagingProvider = context.read<MessagingProvider>();
    final userProvider = context.read<UserProvider>();
    final currentUser = userProvider.currentUser;

    if (currentUser != null) {
      final conversation = messagingProvider.getConversationWithUser(
        currentUser.id,
        widget.partner.id,
      );

      for (final message in conversation) {
        if (message.receiverId == currentUser.id && !message.isRead) {
          messagingProvider.markMessageAsRead(message.id);
        }
      }
    }
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  Future<void> _sendMessage() async {
    if (_messageController.text.trim().isEmpty || _isSending) return;

    final messageText = _messageController.text.trim();
    _messageController.clear();

    await _sendMessageText(messageText);
  }

  Future<void> _sendQuickMessage(String messageText) async {
    if (_isSending) return;

    await _sendMessageText(messageText);
  }

  Future<void> _sendMessageText(String messageText) async {
    setState(() {
      _isSending = true;
    });

    try {
      final messagingProvider = context.read<MessagingProvider>();
      final userProvider = context.read<UserProvider>();
      final notificationService = context.read<NotificationService>();
      final syncService = context.read<SyncService>();

      final currentUser = userProvider.currentUser;
      if (currentUser == null) {
        throw Exception('User not found');
      }

      // Create message
      final message = Message.create(
        senderId: currentUser.id,
        receiverId: widget.partner.id,
        senderName: currentUser.name,
        receiverName: widget.partner.name,
        content: messageText,
      );

      // Add message to provider (saves to local storage)
      await messagingProvider.sendMessage(message);

      // Show notification to receiver
      await notificationService.showMessageNotification(
        senderName: currentUser.name,
        messageContent: messageText,
      );

      // Simulate real-time delivery
      await syncService.simulateMessageDelivery(message);

      // Scroll to bottom
      _scrollToBottom();

      // Simulate auto-reply from the other user
      _simulateAutoReply(messageText);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error sending message: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
      
      // Restore message text if it was typed
      if (_messageController.text.isEmpty) {
        _messageController.text = messageText;
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSending = false;
        });
      }
    }
  }

  void _simulateAutoReply(String userMessage) {
    // Add a delay to simulate typing time
    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;

      final replyMessage = _generateAutoReply(userMessage);
      if (replyMessage != null) {
        _receiveMessage(replyMessage);
      }
    });
  }

  String? _generateAutoReply(String userMessage) {
    final lowerMessage = userMessage.toLowerCase();
    
    // Medical context replies
    if (lowerMessage.contains('hello') || lowerMessage.contains('hi')) {
      return _getRandomReply([
        'Hello! How can I assist you today?',
        'Hi there! What can I help you with?',
        'Good to hear from you! Any updates?',
      ]);
    }
    
    if (lowerMessage.contains('emergency') || lowerMessage.contains('urgent')) {
      return _getRandomReply([
        'I\'m on my way. What\'s the situation?',
        'Emergency noted. Be there shortly.',
        'Understood. Please provide more details.',
        'Copy that. ETA 5 minutes.',
      ]);
    }
    
    if (lowerMessage.contains('patient') && lowerMessage.contains('status')) {
      return _getRandomReply([
        'Patient is stable. Vitals are normal.',
        'Status update: Patient responding well to treatment.',
        'All good here. Patient resting comfortably.',
        'Patient condition improving. Will monitor closely.',
      ]);
    }
    
    if (lowerMessage.contains('assistance') || lowerMessage.contains('help')) {
      return _getRandomReply([
        'Of course! What do you need help with?',
        'I\'m available. What\'s the issue?',
        'Happy to help. What can I assist with?',
        'Sure thing! Give me the details.',
      ]);
    }
    
    if (lowerMessage.contains('meeting') || lowerMessage.contains('schedule')) {
      return _getRandomReply([
        'I\'m free at 2 PM today. Does that work?',
        'How about tomorrow morning at 10 AM?',
        'I can meet after my rounds. Around 3 PM?',
        'Let me check my schedule and get back to you.',
      ]);
    }
    
    if (lowerMessage.contains('lab') || lowerMessage.contains('results')) {
      return _getRandomReply([
        'Lab results look good. No concerns.',
        'Results are in. Everything appears normal.',
        'I\'ve reviewed the lab work. All values are within range.',
        'Lab results show improvement. Great progress!',
      ]);
    }
    
    if (lowerMessage.contains('bp') || lowerMessage.contains('blood pressure')) {
      return _getRandomReply([
        'BP is within normal range now.',
        'Blood pressure has stabilized.',
        'BP readings look good. Continue monitoring.',
        'Pressure is coming down nicely.',
      ]);
    }
    
    if (lowerMessage.contains('chest pain') || lowerMessage.contains('pain')) {
      return _getRandomReply([
        'Have you given pain medication?',
        'Let me know if pain persists.',
        'Pain level on scale of 1-10?',
        'Monitor closely. Call if worsens.',
      ]);
    }
    
    if (lowerMessage.contains('thank') || lowerMessage.contains('thanks')) {
      return _getRandomReply([
        'You\'re welcome!',
        'No problem at all.',
        'Happy to help!',
        'Anytime!',
      ]);
    }
    
    // Generic medical responses
    return _getRandomReply([
      'Understood. I\'ll look into it.',
      'Copy that. Will follow up shortly.',
      'Noted. Thanks for the update.',
      'Got it. I\'ll check on that.',
      'Received. Will handle accordingly.',
      'Acknowledged. Keep me posted.',
    ]);
  }

  String _getRandomReply(List<String> replies) {
    final random = DateTime.now().millisecond % replies.length;
    return replies[random];
  }

  Future<void> _receiveMessage(String messageText) async {
    try {
      final messagingProvider = context.read<MessagingProvider>();
      final userProvider = context.read<UserProvider>();
      final notificationService = context.read<NotificationService>();
      final syncService = context.read<SyncService>();

      final currentUser = userProvider.currentUser;
      if (currentUser == null) return;

      // Create received message (from partner to current user)
      final receivedMessage = Message.create(
        senderId: widget.partner.id,
        receiverId: currentUser.id,
        senderName: widget.partner.name,
        receiverName: currentUser.name,
        content: messageText,
      );

      // Add message to provider
      await messagingProvider.sendMessage(receivedMessage);

      // Show notification
      await notificationService.showMessageNotification(
        senderName: widget.partner.name,
        messageContent: messageText,
      );

      // Simulate delivery
      await syncService.simulateMessageDelivery(receivedMessage);

      // Scroll to bottom
      _scrollToBottom();
    } catch (e) {
      debugPrint('Error receiving message: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: _getUserRoleColor(widget.partner.role),
              child: Text(
                widget.partner.name.split(' ').map((n) => n[0]).take(2).join(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.partner.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    widget.partner.role.displayName,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: Consumer2<MessagingProvider, UserProvider>(
        builder: (context, messagingProvider, userProvider, child) {
          final currentUser = userProvider.currentUser;
          if (currentUser == null) {
            return const Center(child: Text('User not found'));
          }

          final conversation = messagingProvider.getConversationWithUser(
            currentUser.id,
            widget.partner.id,
          );

          return Column(
            children: [
              // Messages list
              Expanded(
                child: conversation.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.message,
                              size: 64,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No messages yet',
                              style: Theme.of(context).textTheme.headlineSmall,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Start a conversation with ${widget.partner.name}',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.all(16),
                        itemCount: conversation.length,
                        itemBuilder: (context, index) {
                          final message = conversation[index];
                          final isMe = message.senderId == currentUser.id;

                          return _MessageBubble(
                            message: message,
                            isMe: isMe,
                          );
                        },
                      ),
              ),

              // Quick message buttons (for demo)
              if (conversation.isEmpty)
                Container(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Text(
                        'Quick Messages (Demo)',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.grey[600],
                            ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _QuickMessageButton(
                            text: 'Hello!',
                            onTap: () => _sendQuickMessage('Hello!'),
                          ),
                          _QuickMessageButton(
                            text: 'How are you?',
                            onTap: () => _sendQuickMessage('How are you?'),
                          ),
                          _QuickMessageButton(
                            text: 'Emergency case update',
                            onTap: () => _sendQuickMessage(
                                'I have an emergency case update for you.'),
                          ),
                          _QuickMessageButton(
                            text: 'Patient status',
                            onTap: () =>
                                _sendQuickMessage('Patient status is stable.'),
                          ),
                          _QuickMessageButton(
                            text: 'Need assistance',
                            onTap: () => _sendQuickMessage(
                                'I need assistance with a case.'),
                          ),
                          _QuickMessageButton(
                            text: 'Meeting request',
                            onTap: () =>
                                _sendQuickMessage('Can we schedule a meeting?'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

              // Message input
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 4,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _messageController,
                        decoration: const InputDecoration(
                          hintText: 'Type a message...',
                          border: OutlineInputBorder(),
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                        ),
                        maxLines: null,
                        textCapitalization: TextCapitalization.sentences,
                        onSubmitted: (_) => _sendMessage(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    FloatingActionButton.small(
                      onPressed: _isSending ? null : _sendMessage,
                      child: _isSending
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor:
                                    AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : const Icon(Icons.send),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Color _getUserRoleColor(UserRole role) {
    switch (role) {
      case UserRole.nurse:
        return Colors.blue;
      case UserRole.doctor:
        return Colors.green;
    }
  }
}

class _MessageBubble extends StatelessWidget {
  final Message message;
  final bool isMe;

  const _MessageBubble({
    required this.message,
    required this.isMe,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment:
            isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isMe) ...[
            CircleAvatar(
              radius: 16,
              backgroundColor: _getUserRoleColor(),
              child: Text(
                message.senderName.split(' ').map((n) => n[0]).take(2).join(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: isMe ? Theme.of(context).primaryColor : Colors.grey[200],
                borderRadius: BorderRadius.circular(20).copyWith(
                  bottomLeft: isMe
                      ? const Radius.circular(20)
                      : const Radius.circular(4),
                  bottomRight: isMe
                      ? const Radius.circular(4)
                      : const Radius.circular(20),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    message.content,
                    style: TextStyle(
                      color: isMe ? Colors.white : Colors.black87,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        DateFormat('HH:mm').format(message.timestamp),
                        style: TextStyle(
                          color: isMe ? Colors.white70 : Colors.grey[600],
                          fontSize: 12,
                        ),
                      ),
                      if (isMe) ...[
                        const SizedBox(width: 4),
                        Icon(
                          message.isSynced ? Icons.done_all : Icons.done,
                          size: 16,
                          color: message.isSynced
                              ? Colors.white70
                              : Colors.white70,
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (isMe) ...[
            const SizedBox(width: 8),
            CircleAvatar(
              radius: 16,
              backgroundColor: Theme.of(context).primaryColor,
              child: Text(
                message.senderName.split(' ').map((n) => n[0]).take(2).join(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Color _getUserRoleColor() {
    // This would need the actual user role, but for now we'll use a default
    return Colors.grey;
  }
}

class _QuickMessageButton extends StatelessWidget {
  final String text;
  final VoidCallback onTap;

  const _QuickMessageButton({
    required this.text,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Theme.of(context).primaryColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Theme.of(context).primaryColor.withOpacity(0.3),
          ),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: Theme.of(context).primaryColor,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
