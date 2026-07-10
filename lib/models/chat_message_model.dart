import 'package:flint_dart/model.dart';
import 'package:flint_dart/schema.dart';

class ChatMessage extends Model<ChatMessage> {
  ChatMessage() : super(() => ChatMessage());

  String get senderEmail => getAttribute('sender_email') ?? '';
  String get receiverEmail => getAttribute('receiver_email') ?? '';
  String get content => getAttribute('content') ?? '';
  bool get isAdmin => (getAttribute('is_admin') ?? 0) == 1;
  String get sentAt => getAttribute('sent_at') ?? '';

  @override
  Table get table => Table(
        name: 'chat_messages',
        columns: [
          Column(name: 'sender_email', type: ColumnType.string, length: 255),
          Column(name: 'receiver_email', type: ColumnType.string, length: 255),
          Column(name: 'content', type: ColumnType.text),
          Column(name: 'is_admin', type: ColumnType.integer),
          Column(name: 'sent_at', type: ColumnType.string, length: 50),
        ],
      );
}
