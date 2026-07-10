import 'package:flint_dart/flint_dart.dart';
import 'package:flint_commerce_starter/models/chat_message_model.dart';
import 'package:flint_commerce_starter/models/user_model.dart';

class ChatController extends Controller {
  // ── Customer WebSocket Connection ──────────────────────────────────────

  Future<void> connectCustomer(Context ctx) async {
    final socket = ctx.socket;
    if (socket == null) return;

    final email = ctx.req.uri.queryParameters['email']?.trim();
    if (email == null || email.isEmpty) {
      Log.warning('[CHAT] WebSocket rejected: email parameter missing.');
      return;
    }

    final normalizedEmail = email.toLowerCase();
    try {
      final existingUser = await User().firstWhere('email', normalizedEmail);
      if (existingUser == null) {
        final prefix = normalizedEmail.split('@').first;
        final name = prefix.isNotEmpty ? prefix : 'Guest Customer';
        await User().create({
          'name': name,
          'email': normalizedEmail,
          'password': 'password123',
          'role': 'customer',
          'shipping_address': '',
        });
        Log.info('[CHAT] Auto-created customer account for $normalizedEmail');
      }
    } catch (e) {
      Log.error('[CHAT] Failed to auto-create user on connection: $e');
    }

    Log.info('[CHAT] Customer connected to WebSocket: $normalizedEmail');
    socket.join(normalizedEmail);

    // Fetch and send message history
    try {
      final messages = await ChatMessage().all();
      final history = messages.where((m) {
        return m.senderEmail == normalizedEmail || m.receiverEmail == normalizedEmail;
      }).toList();
      history.sort((a, b) => a.sentAt.compareTo(b.sentAt));

      socket.emit('history', history.map((m) => m.toMap()).toList());
    } catch (e) {
      Log.error('[CHAT] Failed to load chat history: $e');
    }

    // Listen for incoming messages
    socket.on('message', (data) async {
      try {
        if (data is! Map) return;
        final content = data['content']?.toString().trim() ?? '';
        if (content.isEmpty) return;

        final msg = await ChatMessage().create({
          'sender_email': normalizedEmail,
          'receiver_email': 'admin@auraluxe.com',
          'content': content,
          'is_admin': 0,
          'sent_at': DateTime.now().toUtc().toIso8601String(),
        });

        if (msg != null) {
          // Emit to customer
          socket.emit('message', msg.toMap());
          // Broadcast/emit to Admin namespace
          socket.emitToNamespace('/api/admin/chat/ws', 'message', msg.toMap());
        }
      } catch (e) {
        Log.error('[CHAT] Error handling incoming customer message: $e');
      }
    });
  }

  // ── Admin/Operator WebSocket Connection ───────────────────────────────

  Future<void> connectAdmin(Context ctx) async {
    final socket = ctx.socket;
    if (socket == null) return;

    Log.info('[CHAT] Admin connected to WebSocket');
    socket.join('admin_operators');

    // Listen for incoming replies
    socket.on('message', (data) async {
      try {
        if (data is! Map) return;
        final receiverEmail = data['receiverEmail']?.toString().trim() ?? '';
        final content = data['content']?.toString().trim() ?? '';
        if (receiverEmail.isEmpty || content.isEmpty) return;

        final msg = await ChatMessage().create({
          'sender_email': 'admin@auraluxe.com',
          'receiver_email': receiverEmail,
          'content': content,
          'is_admin': 1,
          'sent_at': DateTime.now().toUtc().toIso8601String(),
        });

        if (msg != null) {
          // Broadcast to all admins connected
          socket.emitToNamespace('/api/admin/chat/ws', 'message', msg.toMap());
          // Emit directly to customer room
          socket.emitToRoomIn('/api/chat/ws', receiverEmail, 'message', msg.toMap());
        }
      } catch (e) {
        Log.error('[CHAT] Error handling operator reply: $e');
      }
    });
  }

  // ── Retrieve specific customer history (HTTP) ──────────────────────────

  Future<Response> history() async {
    try {
      final email = req.uri.queryParameters['email']?.trim();
      if (email == null || email.isEmpty) {
        return res.status(400).json({'status': 'error', 'message': 'Email parameter required.'});
      }

      final messages = await ChatMessage().all();
      final history = messages.where((m) {
        return m.senderEmail == email || m.receiverEmail == email;
      }).toList();
      history.sort((a, b) => a.sentAt.compareTo(b.sentAt));

      return res.json({
        'status': 'success',
        'data': history.map((m) => m.toMap()).toList(),
      });
    } catch (e) {
      return res.status(500).json({'status': 'error', 'message': e.toString()});
    }
  }

  // ── Active Conversations List ──────────────────────────────────────────

  Future<Response> conversations() async {
    try {
      final allMessages = await ChatMessage().all();
      final conversationsMap = <String, Map<String, dynamic>>{};

      for (final msg in allMessages) {
        final customerEmail = msg.senderEmail == 'admin@auraluxe.com'
            ? msg.receiverEmail
            : msg.senderEmail;

        if (customerEmail.isEmpty || customerEmail == 'admin@auraluxe.com') continue;

        final existing = conversationsMap[customerEmail];
        if (existing == null || msg.sentAt.compareTo(existing['sentAt'] as String) > 0) {
          conversationsMap[customerEmail] = {
            'email': customerEmail,
            'lastMessage': msg.content,
            'sentAt': msg.sentAt,
            'isAdmin': msg.isAdmin,
          };
        }
      }

      final list = conversationsMap.values.toList();
      list.sort((a, b) => (b['sentAt'] as String).compareTo(a['sentAt'] as String));


      return res.json({
        'status': 'success',
        'data': list,
      });
    } catch (e) {
      return res.status(500).json({'status': 'error', 'message': e.toString()});
    }
  }
}
