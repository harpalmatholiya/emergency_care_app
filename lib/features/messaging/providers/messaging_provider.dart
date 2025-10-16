import 'package:flutter/foundation.dart';
import '../../../core/database/hive_service.dart';
import '../models/message.dart';

class MessagingProvider extends ChangeNotifier {
  List<Message> _messages = [];
  bool _isLoading = false;
  String? _error;

  List<Message> get messages => _messages;
  bool get isLoading => _isLoading;
  String? get error => _error;

  List<Message> get pendingSyncMessages =>
      _messages.where((message) => !message.isSynced).toList();

  Future<void> loadMessages() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final messagesBox = HiveService.messagesBox;
      final messagesData = messagesBox.values.toList();
      _messages = messagesData.cast<Message>().toList();

      // Sort by timestamp (newest first)
      _messages.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    } catch (e) {
      _error = 'Failed to load messages: $e';
      debugPrint(_error);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> createDummyMessages() async {
    try {
      final messagesBox = HiveService.messagesBox;

      // Check if messages already exist
      if (messagesBox.values.isNotEmpty) return;

      final dummyMessages = [
        // Messages between Nurse Amanda Wilson and Dr. Sarah Johnson
        Message(
          id: 'msg_1',
          senderId: 'nurse_1',
          receiverId: 'doctor_1',
          senderName: 'Nurse Amanda Wilson',
          receiverName: 'Dr. Sarah Johnson',
          content:
              'Good morning Dr. Johnson, I have a patient in Room 201 who needs your attention.',
          timestamp: DateTime.now().subtract(const Duration(hours: 2)),
          isRead: true,
          isSynced: true,
        ),
        Message(
          id: 'msg_2',
          senderId: 'doctor_1',
          receiverId: 'nurse_1',
          senderName: 'Dr. Sarah Johnson',
          receiverName: 'Nurse Amanda Wilson',
          content:
              'Thank you Amanda. I\'ll be there in 10 minutes. What are the symptoms?',
          timestamp:
              DateTime.now().subtract(const Duration(hours: 1, minutes: 50)),
          isRead: true,
          isSynced: true,
        ),
        Message(
          id: 'msg_3',
          senderId: 'nurse_1',
          receiverId: 'doctor_1',
          senderName: 'Nurse Amanda Wilson',
          receiverName: 'Dr. Sarah Johnson',
          content:
              'Patient is experiencing chest pain and shortness of breath. BP is 140/90.',
          timestamp:
              DateTime.now().subtract(const Duration(hours: 1, minutes: 45)),
          isRead: true,
          isSynced: true,
        ),

        // Messages between Nurse James Brown and Dr. Michael Chen
        Message(
          id: 'msg_4',
          senderId: 'nurse_2',
          receiverId: 'doctor_2',
          senderName: 'Nurse James Brown',
          receiverName: 'Dr. Michael Chen',
          content:
              'Dr. Chen, the lab results for patient in Room 305 are ready.',
          timestamp: DateTime.now().subtract(const Duration(minutes: 30)),
          isRead: false,
          isSynced: true,
        ),
        Message(
          id: 'msg_5',
          senderId: 'doctor_2',
          receiverId: 'nurse_2',
          senderName: 'Dr. Michael Chen',
          receiverName: 'Nurse James Brown',
          content: 'Thanks James. I\'ll review them shortly.',
          timestamp: DateTime.now().subtract(const Duration(minutes: 25)),
          isRead: true,
          isSynced: true,
        ),

        // Messages between Nurse Maria Garcia and Dr. Emily Rodriguez
        Message(
          id: 'msg_6',
          senderId: 'nurse_3',
          receiverId: 'doctor_3',
          senderName: 'Nurse Maria Garcia',
          receiverName: 'Dr. Emily Rodriguez',
          content: 'Emergency case in ICU. Patient needs immediate attention.',
          timestamp: DateTime.now().subtract(const Duration(minutes: 15)),
          isRead: false,
          isSynced: false,
        ),
      ];

      for (final message in dummyMessages) {
        await messagesBox.put(message.id, message);
      }

      _messages = dummyMessages;
      _messages.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      notifyListeners();
    } catch (e) {
      debugPrint('Error creating dummy messages: $e');
    }
  }

  Future<void> sendMessage(Message message) async {
    try {
      final messagesBox = HiveService.messagesBox;
      await messagesBox.put(message.id, message);

      _messages.insert(0, message);
      notifyListeners();
    } catch (e) {
      _error = 'Failed to send message: $e';
      debugPrint(_error);
      notifyListeners();
    }
  }

  Future<void> updateMessage(Message message) async {
    try {
      final messagesBox = HiveService.messagesBox;
      await messagesBox.put(message.id, message);

      final index = _messages.indexWhere((msg) => msg.id == message.id);
      if (index != -1) {
        _messages[index] = message;
        notifyListeners();
      }
    } catch (e) {
      _error = 'Failed to update message: $e';
      debugPrint(_error);
      notifyListeners();
    }
  }

  Future<void> markMessageAsRead(String messageId) async {
    final message = getMessageById(messageId);
    if (message != null && !message.isRead) {
      final updatedMessage = message.copyWith(isRead: true);
      await updateMessage(updatedMessage);
    }
  }

  Future<void> markAsSynced(String id) async {
    final message = getMessageById(id);
    if (message != null) {
      final updatedMessage = message.copyWith(isSynced: true);
      await updateMessage(updatedMessage);
    }
  }

  Message? getMessageById(String id) {
    try {
      return _messages.firstWhere((message) => message.id == id);
    } catch (e) {
      return null;
    }
  }

  List<Message> getMessagesBetweenUsers(String userId1, String userId2) {
    return _messages
        .where((message) =>
            (message.senderId == userId1 && message.receiverId == userId2) ||
            (message.senderId == userId2 && message.receiverId == userId1))
        .toList();
  }

  List<Message> getUnreadMessagesForUser(String userId) {
    return _messages
        .where((message) => message.receiverId == userId && !message.isRead)
        .toList();
  }

  List<Message> getMessagesForUser(String userId) {
    return _messages
        .where((message) =>
            message.senderId == userId || message.receiverId == userId)
        .toList();
  }

  List<Message> getConversationWithUser(
      String currentUserId, String otherUserId) {
    final conversation = getMessagesBetweenUsers(currentUserId, otherUserId);
    conversation.sort((a, b) => a.timestamp.compareTo(b.timestamp));
    return conversation;
  }

  int getUnreadCountForUser(String userId) {
    return getUnreadMessagesForUser(userId).length;
  }

  Map<String, List<Message>> getConversationsForUser(String userId) {
    final Map<String, List<Message>> conversations = {};

    for (final message in _messages) {
      String otherUserId;
      if (message.senderId == userId) {
        otherUserId = message.receiverId;
      } else if (message.receiverId == userId) {
        otherUserId = message.senderId;
      } else {
        continue;
      }

      conversations[otherUserId] ??= [];
      conversations[otherUserId]!.add(message);
    }

    // Sort messages in each conversation
    for (final conversation in conversations.values) {
      conversation.sort((a, b) => a.timestamp.compareTo(b.timestamp));
    }

    return conversations;
  }

  List<String> getConversationPartners(String userId) {
    final Set<String> partners = {};

    for (final message in _messages) {
      if (message.senderId == userId) {
        partners.add(message.receiverId);
      } else if (message.receiverId == userId) {
        partners.add(message.senderId);
      }
    }

    return partners.toList();
  }
}
