import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

part 'message.g.dart';

@HiveType(typeId: 4)
class Message extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String senderId;

  @HiveField(2)
  final String receiverId;

  @HiveField(3)
  final String senderName;

  @HiveField(4)
  final String receiverName;

  @HiveField(5)
  final String content;

  @HiveField(6)
  final DateTime timestamp;

  @HiveField(7)
  final bool isRead;

  @HiveField(8)
  final bool isSynced;

  Message({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.senderName,
    required this.receiverName,
    required this.content,
    required this.timestamp,
    this.isRead = false,
    this.isSynced = false,
  });

  factory Message.create({
    required String senderId,
    required String receiverId,
    required String senderName,
    required String receiverName,
    required String content,
  }) {
    return Message(
      id: const Uuid().v4(),
      senderId: senderId,
      receiverId: receiverId,
      senderName: senderName,
      receiverName: receiverName,
      content: content,
      timestamp: DateTime.now(),
    );
  }

  Message copyWith({
    String? id,
    String? senderId,
    String? receiverId,
    String? senderName,
    String? receiverName,
    String? content,
    DateTime? timestamp,
    bool? isRead,
    bool? isSynced,
  }) {
    return Message(
      id: id ?? this.id,
      senderId: senderId ?? this.senderId,
      receiverId: receiverId ?? this.receiverId,
      senderName: senderName ?? this.senderName,
      receiverName: receiverName ?? this.receiverName,
      content: content ?? this.content,
      timestamp: timestamp ?? this.timestamp,
      isRead: isRead ?? this.isRead,
      isSynced: isSynced ?? this.isSynced,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'senderId': senderId,
      'receiverId': receiverId,
      'senderName': senderName,
      'receiverName': receiverName,
      'content': content,
      'timestamp': timestamp.toIso8601String(),
      'isRead': isRead,
      'isSynced': isSynced,
    };
  }

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: json['id'],
      senderId: json['senderId'],
      receiverId: json['receiverId'],
      senderName: json['senderName'],
      receiverName: json['receiverName'],
      content: json['content'],
      timestamp: DateTime.parse(json['timestamp']),
      isRead: json['isRead'] ?? false,
      isSynced: json['isSynced'] ?? false,
    );
  }
}
