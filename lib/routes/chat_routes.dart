import 'package:flint_dart/flint_dart.dart';
import 'package:flint_commerce_starter/controllers/chat_controller.dart';

class ChatRoutes extends RouteGroup {
  @override
  String get prefix => '/api';

  @override
  List<Middleware> get middlewares => [];

  @override
  void register(Flint app) {
    final chat = app.controller(ChatController.new);

    // WebSocket Upgrades
    app.websocket('/api/chat/ws', (Context c) => ChatController().connectCustomer(c));
    app.websocket('/api/admin/chat/ws', (Context c) => ChatController().connectAdmin(c));

    // HTTP Endpoint for Conversation List & History
    chat.get('/admin/chat/conversations', (c) => c.conversations());
    chat.get('/admin/chat/history', (c) => c.history());
  }
}
