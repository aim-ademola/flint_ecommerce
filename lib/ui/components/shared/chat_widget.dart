import 'dart:convert';
import 'dart:js_interop';
import 'package:flint_dart/flint_ui.dart';
import 'package:flint_commerce_starter/ui/services/customer_session.dart';
import 'package:universal_web/web.dart' as web;

class ChatWidget extends StatefulComponent {
  ChatWidget(this._props);

  final Map<String, dynamic> _props;

  bool isOpen = false;
  String email = '';
  String chatInput = '';
  List<Map<String, dynamic>> messages = [];
  web.WebSocket? socket;

  final FormController emailForm = useForm({'email': ''});

  @override
  void didMount() {
    // If customer is logged in, auto-fill email
    final user = customerSession.user;
    if (user != null && user['email'] != null) {
      email = user['email'].toString();
      _connectWebSocket();
    }
  }

  @override
  void willUnmount() {
    _disconnectWebSocket();
  }

  void _connectWebSocket() {
    if (socket != null) return;

    try {
      final host = web.window.location.host;
      final protocol =
          web.window.location.protocol == 'https:' ? 'wss:' : 'ws:';
      final wsUrl =
          '$protocol//$host/api/chat/ws?email=${Uri.encodeComponent(email)}';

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

          if (eventType == 'history' && eventData is List) {
            setState(() {
              messages =
                  eventData.map((m) => Map<String, dynamic>.from(m)).toList();
            });
            _scrollToBottom();
          } else if (eventType == 'message' && eventData is Map) {
            setState(() {
              messages.add(Map<String, dynamic>.from(eventData));
            });
            _scrollToBottom();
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

  void startChat(Object event) {
    FlintEvent.preventDefault(event);
    final inputEmail = emailForm.data['email']?.toString().trim() ?? '';
    if (inputEmail.isEmpty) return;

    setState(() {
      email = inputEmail;
    });
    _connectWebSocket();
  }

  void sendMessage() {
    final text = chatInput.trim();
    if (text.isEmpty || socket == null) return;

    try {
      final payload = jsonEncode({
        'event': 'message',
        'data': {'content': text},
      });
      socket?.send(payload.toJS);
      setState(() {
        chatInput = '';
      });
    } catch (_) {}
  }

  void _scrollToBottom() {
    // Standard delay to ensure elements render in DOM before scroll
    Future.delayed(const Duration(milliseconds: 100), () {
      try {
        final element = web.document.getElementById('chat-timeline-scroll');
        if (element != null) {
          element.scrollTop = element.scrollHeight;
        }
      } catch (_) {}
    });
  }

  @override
  View build() {
    return Container(
      dartStyle: const DartStyle(
        position: Position.fixed,
        bottom: '24px',
        right: '24px',
        zIndex: 1000,
        display: Display.flex,
        flexDirection: FlexDirection.column,
        alignItems: AlignItems.end,
      ),
      children: [
        if (isOpen) _chatCard(),
        _chatBubbleButton(),
      ],
    );
  }

  View _chatBubbleButton() {
    return Button(
      onPressed: (_) {
        setState(() {
          isOpen = !isOpen;
        });
        if (isOpen && email.isNotEmpty) {
          _connectWebSocket();
        }
      },
      variant: ButtonVariant.solid,
      dartStyle: const DartStyle(
        width: '56px',
        height: '56px',
        radius: '50px',
        background: 'linear-gradient(135deg, #6366f1, #4f46e5)',
        color: Colors.white,
        display: Display.flex,
        alignItems: AlignItems.center,
        justifyContent: JustifyContent.center,
        fontSize: '24px',
        shadow: '0 8px 30px rgba(79, 70, 229, 0.4)',
        border: Border.all(color: 'transparent'),
        cursor: Cursor.pointer,
      ),
      child: isOpen ? '✕' : '💬',
    );
  }

  View _chatCard() {
    return Container(
      dartStyle: const DartStyle(
        width: '360px',
        height: '460px',
        background: 'rgba(255, 255, 255, 0.95)',
        border: Border.all(color: '#e2e8f0'),
        radius: '20px',
        shadow:
            '0 20px 25px -5px rgba(0, 0, 0, 0.1), 0 10px 10px -5px rgba(0, 0, 0, 0.04)',
        margin: EdgeInsets.only(bottom: '16px'),
        display: Display.flex,
        flexDirection: FlexDirection.column,
        overflow: Overflow.hidden,
      ),
      children: [
        _chatHeader(),
        if (email.isEmpty) _emailPrompt() else _chatArea(),
      ],
    );
  }

  View _chatHeader() {
    return Container(
      dartStyle: const DartStyle(
        padding: EdgeInsets.symmetric(horizontal: '18px', vertical: '14px'),
        background: 'linear-gradient(135deg, #6366f1, #4f46e5)',
        color: Colors.white,
        display: Display.flex,
        alignItems: AlignItems.center,
        gap: '10px',
      ),
      children: [
        Container(
          dartStyle: const DartStyle(
            width: '8px',
            height: '8px',
            radius: '50px',
            background: '#10b981',
          ),
        ),
        Column(
          children: [
            Text.strong('Aura Luxe Support',
                dartStyle:
                    const DartStyle(fontSize: '15px', color: Colors.white)),
            Text.p('Live Chat Support',
                dartStyle: const DartStyle(
                    fontSize: '11px',
                    color: '#e0e7ff',
                    margin: EdgeInsets.all(0))),
          ],
        ),
      ],
    );
  }

  View _emailPrompt() {
    return Container(
      dartStyle: const DartStyle(
        padding: EdgeInsets.all('20px'),
        display: Display.flex,
        flexDirection: FlexDirection.column,
        justifyContent: JustifyContent.center,
        gap: '14px',
        flex: 1,
      ),
      children: [
        Text.p(
          'Welcome to live support. Please enter your email address to connect with an assistant.',
          dartStyle: const DartStyle(
              fontSize: '14px',
              color: '#64748b',
              lineHeight: 1.5,
              margin: EdgeInsets.all(0)),
        ),
        Form(
          onSubmit: startChat,
          children: [
            TextField(
              name: 'email',
              label: 'Email Address',
              controller: emailForm.controller('email'),
              placeholder: 'you@example.com',
              inputDartStyle: const DartStyle(
                height: '42px',
                width: '100%',
                padding: EdgeInsets.symmetric(horizontal: '12px'),
                radius: '8px',
                border: Border.all(color: '#cbd5e1'),
                fontSize: '14px',
              ),
              dartStyle:
                  const DartStyle(margin: EdgeInsets.only(bottom: '12px')),
            ),
            Button(
              child: 'Start Chat',
              variant: ButtonVariant.solid,
              props: const {'type': 'submit'},
              dartStyle: const DartStyle(
                width: '100%',
                height: '42px',
                radius: '8px',
                background: '#4f46e5',
                color: Colors.white,
                fontWeight: 700,
                border: Border.all(color: 'transparent'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  View _chatArea() {
    return Container(
      dartStyle: const DartStyle(
        display: Display.flex,
        flexDirection: FlexDirection.column,
        flex: 1,
        overflow: Overflow.hidden,
      ),
      children: [
        // Message Timeline
        Container(
          props: const {'id': 'chat-timeline-scroll'},
          dartStyle: const DartStyle(
            flex: 1,
            padding: EdgeInsets.all('16px'),
            overflowY: Overflow.auto,
            display: Display.flex,
            flexDirection: FlexDirection.column,
            gap: '12px',
          ),
          children: [
            if (messages.isEmpty)
              Text.p(
                'Connecting to an administrator...',
                dartStyle: const DartStyle(
                    color: '#94a3b8',
                    fontSize: '13px',
                    textAlign: TextAlign.center),
              ),
            for (final msg in messages) _messageBubble(msg),
          ],
        ),

        // Message Input Footer
        Container(
          dartStyle: const DartStyle(
            padding: EdgeInsets.all('12px'),
            background: '#f8fafc',
            display: Display.flex,
            gap: '8px',
            alignItems: AlignItems.center,
          ),
          children: [
            TextField(
              name: 'chatInput',
              placeholder: 'Type a message...',
              value: chatInput,
              onChanged: (event) {
                setState(() {
                  chatInput = FlintEvent.value(event);
                });
              },
              inputDartStyle: const DartStyle(
                height: '38px',
                width: '100%',
                padding: EdgeInsets.symmetric(horizontal: '12px'),
                radius: '20px',
                border: Border.all(color: '#e2e8f0'),
                background: '#ffffff',
                fontSize: '13px',
              ),
              dartStyle: const DartStyle(flex: 1),
            ),
            Button(
              child: 'Send',
              onPressed: (_) => sendMessage(),
              variant: ButtonVariant.solid,
              dartStyle: const DartStyle(
                height: '38px',
                radius: '20px',
                background: '#4f46e5',
                color: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: '14px'),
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
        justifyContent: isAdmin ? JustifyContent.start : JustifyContent.end,
      ),
      children: [
        Container(
          dartStyle: DartStyle(
            maxWidth: '80%',
            padding: const EdgeInsets.symmetric(
                horizontal: '12px', vertical: '10px'),
            radius: '14px',
            background: isAdmin ? '#f1f5f9' : '#e0e7ff',
            color: isAdmin ? '#1e293b' : '#312e81',
          ),
          children: [
            Text.span(
              msg['content']?.toString() ?? '',
              dartStyle: const DartStyle(fontSize: '13px', lineHeight: 1.4),
            ),
          ],
        ),
      ],
    );
  }
}
