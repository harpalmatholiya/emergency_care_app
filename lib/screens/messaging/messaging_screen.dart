import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../features/messaging/providers/messaging_provider.dart';
import '../../features/messaging/providers/user_provider.dart';
import '../../features/messaging/models/message.dart';
import '../../features/messaging/models/user.dart';
import 'chat_screen.dart';
import 'start_chat_screen.dart';

class MessagingScreen extends StatefulWidget {
  const MessagingScreen({super.key});

  @override
  State<MessagingScreen> createState() => _MessagingScreenState();
}

class _MessagingScreenState extends State<MessagingScreen> {
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MessagingProvider>().loadMessages();
    });
  }

  List<String> get _conversationPartners {
    final messagingProvider = context.read<MessagingProvider>();
    final userProvider = context.read<UserProvider>();
    final currentUser = userProvider.currentUser;

    if (currentUser == null) return [];

    final partners = messagingProvider.getConversationPartners(currentUser.id);

    // Filter by search query
    if (_searchQuery.isNotEmpty) {
      return partners.where((partnerId) {
        final partner = userProvider.getUserById(partnerId);
        return partner?.name
                .toLowerCase()
                .contains(_searchQuery.toLowerCase()) ??
            false;
      }).toList();
    }

    return partners;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // Search bar
          Container(
            padding: const EdgeInsets.all(16),
            color: Theme.of(context).primaryColor.withOpacity(0.1),
            child: TextField(
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
              decoration: InputDecoration(
                hintText: 'Search conversations...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          setState(() {
                            _searchQuery = '';
                          });
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
          ),

          // Conversations list
          Expanded(
            child: Consumer2<MessagingProvider, UserProvider>(
              builder: (context, messagingProvider, userProvider, child) {
                if (messagingProvider.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (messagingProvider.error != null) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error, size: 64, color: Colors.red),
                        const SizedBox(height: 16),
                        Text(
                          'Error loading messages',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 8),
                        Text(messagingProvider.error!),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () => messagingProvider.loadMessages(),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  );
                }

                final currentUser = userProvider.currentUser;
                if (currentUser == null) {
                  return const Center(
                    child: Text('Please select a user to continue'),
                  );
                }

                final conversationPartners = _conversationPartners;

                if (conversationPartners.isEmpty) {
                  return Center(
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
                          _searchQuery.isNotEmpty
                              ? 'No conversations match your search'
                              : 'No conversations yet',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _searchQuery.isNotEmpty
                              ? 'Try a different search term'
                              : 'Start a conversation with someone',
                          style: Theme.of(context).textTheme.bodyMedium,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 24),
                        if (_searchQuery.isEmpty)
                          ElevatedButton.icon(
                            onPressed: () => _navigateToStartChat(),
                            icon: const Icon(Icons.add_comment),
                            label: const Text('Start New Chat'),
                          ),
                      ],
                    ),
                  );
                }

                return Column(
                  children: [
                    // Start Chat Button
                    if (_searchQuery.isEmpty)
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () => _navigateToStartChat(),
                            icon: const Icon(Icons.add_comment),
                            label: const Text('Start New Chat'),
                          ),
                        ),
                      ),

                    // Conversations List
                    Expanded(
                      child: RefreshIndicator(
                        onRefresh: () => messagingProvider.loadMessages(),
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: conversationPartners.length,
                          itemBuilder: (context, index) {
                            final partnerId = conversationPartners[index];
                            final partner = userProvider.getUserById(partnerId);
                            if (partner == null) return const SizedBox.shrink();

                            return _ConversationCard(
                              partner: partner,
                              onTap: () => _navigateToChat(partner),
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _navigateToChat(User partner) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ChatScreen(
          partner: partner,
        ),
      ),
    );
  }

  void _navigateToStartChat() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const StartChatScreen(),
      ),
    );
  }
}

class _ConversationCard extends StatelessWidget {
  final User partner;
  final VoidCallback onTap;

  const _ConversationCard({
    required this.partner,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer2<MessagingProvider, UserProvider>(
      builder: (context, messagingProvider, userProvider, child) {
        final currentUser = userProvider.currentUser;
        if (currentUser == null) return const SizedBox.shrink();

        final conversation = messagingProvider.getConversationWithUser(
          currentUser.id,
          partner.id,
        );

        if (conversation.isEmpty) return const SizedBox.shrink();

        final lastMessage = conversation.last;
        final unreadCount =
            messagingProvider.getUnreadCountForUser(currentUser.id);

        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  // Avatar
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: _getUserRoleColor(partner.role),
                    child: Text(
                      partner.name.split(' ').map((n) => n[0]).take(2).join(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),

                  // Conversation info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                partner.name,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                            ),
                            Text(
                              DateFormat('HH:mm').format(lastMessage.timestamp),
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: Colors.grey[600],
                                  ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                lastMessage.content,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                      color: Colors.grey[600],
                                    ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (unreadCount > 0)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Theme.of(context).primaryColor,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '$unreadCount',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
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
