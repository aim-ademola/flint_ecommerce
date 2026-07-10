import 'dart:convert';
import 'dart:js_interop';
import 'package:flint_dart/flint_ui.dart';
import 'package:flint_commerce_starter/ui/services/commerce_api_client.dart';
import 'package:universal_web/web.dart' as web;

class AdminChatPage extends StatefulComponent {
  AdminChatPage(this._props) {
    _conversations = ResourceController<Map<String, dynamic>>(
      initialData: const {'conversations': []},
      loader: () async {
        final res = await CommerceApiClient.fetchChatConversations();
        return {'conversations': res['data'] ?? []};
      },
    );
  }

  final Map<String, dynamic> _props;
  late final ResourceController<Map<String, dynamic>> _conversations;

  String? activeEmail;
  List<Map<String, dynamic>> activeMessages = [];
  String replyText = '';
  web.WebSocket? socket;

  @override
  void didMount() {
    _conversations.refresh(silent: true);
    _connectWebSocket();
  }

  @override
  void willUnmount() {
    _disconnectWebSocket();
    _conversations.dispose();
  }

  void _connectWebSocket() {
    if (socket != null) return;

    try {
      final host = web.window.location.host;
      final protocol = web.window.location.protocol == 'https:' ? 'wss:' : 'ws:';
      final wsUrl = '$protocol//$host/api/admin/chat/ws';

      final ws = web.WebSocket(wsUrl);
      socket = ws;

      ws.onmessage = ((web.MessageEvent event) {
        try {
          final data = event.data;
          if (data == null) return;
          final text = (data as JSString).toDart;
          final payload = jsonDecode(text);

          final eventType = payload['event'];
          final eventData = payload['data'];

          if (eventType == 'message' && eventData is Map) {
            final msg = Map<String, dynamic>.from(eventData);
            final customerEmail = msg['sender_email'] == 'admin@auraluxe.com'
                ? msg['receiver_email']
                : msg['sender_email'];

            // Refresh conversations list to update previews
            _conversations.refresh(silent: true);

            // If the incoming message is for the currently selected customer, append it
            if (activeEmail != null && activeEmail == customerEmail) {
              setState(() {
                activeMessages.add(msg);
              });
              _scrollToBottom();
            }
          }
        } catch (_) {}
      }).toJS;

      ws.onclose = (() {
        socket = null;
      }).toJS;
    } catch (_) {}
  }

  void _disconnectWebSocket() {
    try {
      socket?.close();
    } catch (_) {}
    socket = null;
  }

  Future<void> selectConversation(String email) async {
    setState(() {
      activeEmail = email;
      activeMessages = [];
    });

    try {
      final res = await CommerceApiClient.fetchChatHistory(email);
      setState(() {
        activeMessages = List<Map<String, dynamic>>.from(res['data'] ?? []);
      });
      _scrollToBottom();
    } catch (_) {}
  }

  void sendReply() {
    final text = replyText.trim();
    if (text.isEmpty || activeEmail == null || socket == null) return;

    try {
      final payload = jsonEncode({
        'event': 'message',
        'data': {
          'receiverEmail': activeEmail,
          'content': text,
        },
      });
      socket?.send(payload.toJS);
      setState(() {
        replyText = '';
      });
    } catch (_) {}
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      try {
        final element = web.document.getElementById('admin-chat-scroll');
        if (element != null) {
          element.scrollTop = element.scrollHeight;
        }
      } catch (_) {}
    });
  }

  @override
  View build() {
    return ResourceView<Map<String, dynamic>>(_conversations, (snapshot) {
      final list = _mapList(snapshot.data?['conversations']);
      return Container(
        props: const {'role': 'main'},
        dartStyle: const DartStyle(
          minHeight: '100vh',
          display: Display.grid,
          gridTemplateColumns: '280px minmax(0, 1fr)',
          background: '#f6f7f9',
          color: '#111827',
        ),
        children: [
          _sidebar(),
          _content(list, snapshot.isLoading),
        ],
      );
    });
  }

  View _sidebar() {
    return Container(
      dartStyle: const DartStyle(
        padding: EdgeInsets.all('24px'),
        background: 'linear-gradient(180deg, #1e1b4b, #0f172a)',
        borderRight: Border.all(color: 'rgba(255, 255, 255, 0.08)'),
        color: Colors.white,
        display: Display.flex,
        flexDirection: FlexDirection.column,
        gap: '28px',
      ),
      children: [
        Row(
          dartStyle: const DartStyle(gap: '12px', alignItems: AlignItems.center),
          children: [
            Container(
              dartStyle: const DartStyle(
                width: '32px',
                height: '32px',
                radius: '10px',
                background: 'linear-gradient(135deg, #6366f1, #4f46e5)',
                shadow: '0 4px 12px rgba(99, 102, 241, 0.3)',
              ),
            ),
            Text.strong('Aura Luxe', dartStyle: const DartStyle(color: Colors.white, fontSize: '16px', letterSpacing: '-0.02em')),
          ],
        ),
        Column(
          children: [
            _sidebarLink('Dashboard', '/admin'),
            _sidebarLink('Products', '/admin/products'),
            _sidebarLink('Categories', '/admin/categories'),
            _sidebarLink('Blogs', '/admin/blogs'),
            _sidebarLink('Orders', '/admin/orders'),
            _sidebarLink('Users', '/admin/users'),
            _sidebarLink('Coupons', '/admin/coupons'),
            _sidebarLink('Inbox', '/admin/chat'),
          ],
        ),
        Container(dartStyle: const DartStyle(flex: 1)),
        Link(
          href: '/store',
          child: 'Storefront ↗',
          dartStyle: const DartStyle(
            display: Display.flex,
            justifyContent: JustifyContent.center,
            alignItems: AlignItems.center,
            height: '42px',
            radius: '10px',
            background: 'rgba(255, 255, 255, 0.03)',
            border: Border.all(color: 'rgba(255, 255, 255, 0.08)'),
            color: '#94a3b8',
            fontSize: '13px',
            fontWeight: 600,
            textDecoration: TextDecorationStyle.none,
            transition: 'all 0.2s ease',
            hover: DartStyle(
              background: 'rgba(255, 255, 255, 0.08)',
              color: Colors.white,
              border: Border.all(color: 'rgba(255, 255, 255, 0.15)'),
            ),
          ),
        ),
      ],
    );
  }

  View _sidebarLink(String label, String route) {
    final isActive = label == 'Inbox';
    return Link(
      href: route,
      child: label,
      dartStyle: DartStyle(
        display: Display.block,
        margin: const EdgeInsets.only(bottom: '6px'),
        padding: const EdgeInsets.symmetric(horizontal: '16px', vertical: '12px'),
        radius: '10px',
        background: isActive ? 'linear-gradient(90deg, rgba(99, 102, 241, 0.12), rgba(99, 102, 241, 0.02))' : 'transparent',
        color: isActive ? '#a5b4fc' : '#94a3b8',
        fontWeight: isActive ? 700 : 500,
        fontSize: '14px',
        textDecoration: TextDecorationStyle.none,
        borderLeft: isActive ? const Border(width: 3, color: '#6366f1') : const Border(width: 0, color: Colors.transparent),
        transition: 'all 0.2s ease',
        hover: DartStyle(
          background: 'rgba(255, 255, 255, 0.04)',
          color: Colors.white,
        ),
      ),
    );
  }

  View _content(List<Map<String, String>> conversationsList, bool loading) {
    return Container(
      dartStyle: const DartStyle(
        padding: EdgeInsets.all('28px'),
        display: Display.flex,
        flexDirection: FlexDirection.column,
        gap: '22px',
        height: '100vh',
      ),
      children: [
        // Header
        Row(
          dartStyle: const DartStyle(
            display: Display.flex,
            justifyContent: JustifyContent.between,
            alignItems: AlignItems.center,
          ),
          children: [
            Column(
              children: [
                Text.p(
                  'Operator Workspace',
                  dartStyle: const DartStyle(margin: EdgeInsets.all(0), color: '#6b7280', fontWeight: 800),
                ),
                Text.h1(
                  'Support Inbox',
                  dartStyle: const DartStyle(margin: EdgeInsets.only(top: '6px'), fontSize: '34px', lineHeight: 1.1),
                ),
              ],
            ),
            if (loading)
              Text.span(
                'Refreshing inbox...',
                dartStyle: const DartStyle(color: '#94a3b8', fontSize: '13px'),
              ),
          ],
        ),

        // Split Panel Container
        Container(
          dartStyle: const DartStyle(
            flex: 1,
            display: Display.grid,
            gridTemplateColumns: '320px minmax(0, 1fr)',
            background: '#ffffff',
            radius: '16px',
            border: Border.all(color: '#e5e7eb'),
            overflow: Overflow.hidden,
            height: '75vh',
          ),
          children: [
            _conversationsListPanel(conversationsList),
            _chatBoxPanel(),
          ],
        ),
      ],
    );
  }

  View _conversationsListPanel(List<Map<String, String>> list) {
    return Container(
      dartStyle: const DartStyle(
        borderRight: Border.all(color: '#e5e7eb'),
        display: Display.flex,
        flexDirection: FlexDirection.column,
        background: '#f8fafc',
      ),
      children: [
        Container(
          dartStyle: const DartStyle(
            padding: EdgeInsets.all('16px'),
            borderBottom: Border.all(color: '#e5e7eb'),
          ),
          children: [
            Text.strong('Active Chats', dartStyle: const DartStyle(fontSize: '15px', color: '#1e293b')),
          ],
        ),
        Container(
          dartStyle: const DartStyle(
            flex: 1,
            overflowY: Overflow.auto,
            display: Display.flex,
            flexDirection: FlexDirection.column,
          ),
          children: [
            if (list.isEmpty)
              Container(
                dartStyle: const DartStyle(padding: EdgeInsets.all('20px'), textAlign: TextAlign.center),
                children: [
                  Text.span('No support chats active.', dartStyle: const DartStyle(color: '#94a3b8', fontSize: '14px')),
                ],
              )
            else
              for (final convo in list) _conversationRow(convo),
          ],
        ),
      ],
    );
  }

  View _conversationRow(Map<String, String> convo) {
    final email = convo['email'] ?? '';
    final isSelected = activeEmail == email;
    final lastMsg = convo['lastMessage'] ?? '';
    final displayMsg = lastMsg.length > 30 ? '${lastMsg.substring(0, 27)}...' : lastMsg;

    return Button(
      onPressed: (_) => selectConversation(email),
      variant: ButtonVariant.ghost,
      dartStyle: DartStyle(
        display: Display.block,
        textAlign: TextAlign.left,
        width: '100%',
        padding: const EdgeInsets.symmetric(horizontal: '16px', vertical: '14px'),
        border: Border.all(color: 'transparent'),
        background: isSelected ? 'rgba(79, 70, 229, 0.08)' : 'transparent',
        radius: '0px',
        borderBottom: const Border.all(color: '#e5e7eb'),
        cursor: Cursor.pointer,
      ),
      style: const {
        'hover': {'background': 'rgba(79, 70, 229, 0.04)'}
      },
      child: Column(
        dartStyle: const DartStyle(alignItems: AlignItems.start, gap: '4px'),
        children: [
          Row(
            dartStyle: const DartStyle(justifyContent: JustifyContent.between, width: '100%'),
            children: [
              Text.strong(email, dartStyle: DartStyle(fontSize: '13px', color: isSelected ? '#4f46e5' : '#1e293b')),
              Container(
                dartStyle: const DartStyle(
                  width: '6px',
                  height: '6px',
                  radius: '50px',
                  background: '#10b981',
                ),
              ),
            ],
          ),
          Text.p(displayMsg, dartStyle: const DartStyle(fontSize: '12px', color: '#64748b', margin: EdgeInsets.all(0))),
        ],
      ),
    );
  }

  View _chatBoxPanel() {
    if (activeEmail == null) {
      return Container(
        dartStyle: const DartStyle(
          display: Display.flex,
          flexDirection: FlexDirection.column,
          alignItems: AlignItems.center,
          justifyContent: JustifyContent.center,
          background: '#ffffff',
          flex: 1,
        ),
        children: [
          Text.span('💬', dartStyle: const DartStyle(fontSize: '48px', margin: EdgeInsets.only(bottom: '12px'))),
          Text.h2('No Conversation Selected', dartStyle: const DartStyle(fontSize: '18px', color: '#64748b')),
          Text.p('Select a customer chat thread from the left pane to begin messaging.',
              dartStyle: const DartStyle(fontSize: '14px', color: '#94a3b8', margin: EdgeInsets.only(top: '6px'))),
        ],
      );
    }

    return Container(
      dartStyle: const DartStyle(
        display: Display.flex,
        flexDirection: FlexDirection.column,
        background: '#ffffff',
        flex: 1,
        overflow: Overflow.hidden,
      ),
      children: [
        // Active Convo Header
        Container(
          dartStyle: const DartStyle(
            padding: EdgeInsets.symmetric(horizontal: '20px', vertical: '16px'),
            borderBottom: Border.all(color: '#e5e7eb'),
            display: Display.flex,
            justifyContent: JustifyContent.between,
            alignItems: AlignItems.center,
          ),
          children: [
            Column(
              children: [
                Text.strong(activeEmail!, dartStyle: const DartStyle(fontSize: '16px')),
                Text.p('Support Session', dartStyle: const DartStyle(fontSize: '12px', color: '#10b981', margin: EdgeInsets.all(0))),
              ],
            ),
          ],
        ),

        // Message Feed Timeline
        Container(
          props: const {'id': 'admin-chat-scroll'},
          dartStyle: const DartStyle(
            flex: 1,
            padding: EdgeInsets.all('20px'),
            overflowY: Overflow.auto,
            display: Display.flex,
            flexDirection: FlexDirection.column,
            gap: '16px',
            background: '#f8fafc',
          ),
          children: [
            for (final msg in activeMessages) _messageBubble(msg),
          ],
        ),

        // Message Input Footer
        Container(
          dartStyle: const DartStyle(
            padding: EdgeInsets.all('16px'),
            borderTop: Border.all(color: '#e5e7eb'),
            display: Display.flex,
            gap: '12px',
            alignItems: AlignItems.center,
            background: '#ffffff',
          ),
          children: [
            TextField(
              name: 'replyText',
              placeholder: 'Type your reply here...',
              value: replyText,
              onChanged: (event) {
                setState(() {
                  replyText = FlintEvent.value(event);
                });
              },
              inputDartStyle: const DartStyle(
                height: '42px',
                width: '100%',
                padding: EdgeInsets.symmetric(horizontal: '16px'),
                radius: '24px',
                border: Border.all(color: '#cbd5e1'),
                background: '#f8fafc',
                fontSize: '14px',
              ),
              dartStyle: const DartStyle(flex: 1),
            ),
            Button(
              child: 'Send Message',
              onPressed: (_) => sendReply(),
              variant: ButtonVariant.solid,
              dartStyle: const DartStyle(
                height: '42px',
                radius: '24px',
                background: 'linear-gradient(135deg, #6366f1, #4f46e5)',
                color: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: '24px'),
                fontWeight: 700,
                border: Border.all(color: 'transparent'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  View _messageBubble(Map<String, dynamic> msg) {
    final isAdmin = (msg['is_admin'] ?? 0) == 1 || msg['isAdmin'] == true;
    return Container(
      dartStyle: DartStyle(
        display: Display.flex,
        justifyContent: isAdmin ? JustifyContent.end : JustifyContent.start,
      ),
      children: [
        Container(
          dartStyle: DartStyle(
            maxWidth: '65%',
            padding: const EdgeInsets.symmetric(horizontal: '16px', vertical: '12px'),
            radius: '14px',
            background: isAdmin ? '#4f46e5' : '#ffffff',
            color: isAdmin ? Colors.white : '#1e293b',
            border: isAdmin ? null : Border.all(color: '#cbd5e1'),
            shadow: '0 1px 2px 0 rgba(0, 0, 0, 0.05)',
          ),
          children: [
            Text.span(
              msg['content']?.toString() ?? '',
              dartStyle: const DartStyle(fontSize: '14px', lineHeight: 1.5),
            ),
          ],
        ),
      ],
    );
  }

  List<Map<String, String>> _mapList(Object? raw) {
    if (raw is List) {
      return raw.whereType<Map>().map((item) {
        return {
          for (final entry in item.entries) entry.key.toString(): entry.value?.toString() ?? '',
        };
      }).toList();
    }
    return const [];
  }
}
