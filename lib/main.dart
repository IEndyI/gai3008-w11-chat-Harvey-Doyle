import 'package:flutter/material.dart';

void main() => runApp(const ChatLabApp());

class ChatLabApp extends StatelessWidget {
  const ChatLabApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AI Chat — 실습 1',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2F6FE4)),
        useMaterial3: true,
      ),
      home: const ChatPage(),
    );
  }
}

/// 대화 한 줄. 서버 없이 화면만 만들기 위한 최소 모델.
class ChatMessage {
  const ChatMessage({
    required this.text,
    required this.isUser,
    this.isError = false,
    this.retryText,
  });

  final String text;
  final bool isUser;

  /// 실습 4 — 응답을 받지 못했을 때 보여 주는 오류 말풍선인지.
  final bool isError;

  /// 오류 말풍선에서 "다시 시도"를 누르면 다시 보낼 질문.
  final String? retryText;
}

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  /// 실습용 가짜 대화 — API를 붙이기 전까지 이 목록으로 화면을 만든다.
  final List<ChatMessage> _messages = [
    ChatMessage(text: '오늘 뭐 배워?', isUser: true),
    ChatMessage(text: 'AI 챗봇에 움직이는 응답을 붙입니다.', isUser: false),
    ChatMessage(text: '타이핑 점은 왜 필요해요?', isUser: true),
    ChatMessage(text: '응답이 1초를 넘으면 앱이 멈춘 것처럼 보이기 때문입니다.', isUser: false),
  ];

  final TextEditingController _controller = TextEditingController();

  /// 아직 답을 못 받은 질문 수. 0보다 크면 "입력 중" 점을 보여 준다.
  int _pending = 0;

  /// 실습 4 — 켜 두면 가짜 서버가 일부러 실패한다. (오류 화면 시연용)
  bool _offline = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// 가짜 서버. 오프라인이면 예외를 던진다. (다음 실습에서 진짜 API로 교체)
  Future<String> _fakeApi(String question) async {
    await Future.delayed(const Duration(milliseconds: 1500));
    if (_offline) {
      throw Exception('network unavailable');
    }
    return '(가짜 응답) 다음 실습에서 진짜 AI 답변을 붙입니다.';
  }

  /// 질문 하나를 보내고, 성공하면 답을, 실패하면 오류 말풍선을 붙인다.
  Future<void> _requestReply(String question) async {
    setState(() => _pending++);
    try {
      final answer = await _fakeApi(question);
      if (!mounted) return;
      setState(() => _messages.add(ChatMessage(text: answer, isUser: false)));
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _messages.add(ChatMessage(
          text: '응답을 받지 못했어요. 네트워크를 확인하고 다시 시도해 주세요.',
          isUser: false,
          isError: true,
          retryText: question,
        ));
      });
    } finally {
      if (mounted) setState(() => _pending--);
    }
  }

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    setState(() => _messages.add(ChatMessage(text: text, isUser: true)));
    _controller.clear();
    _requestReply(text);
  }

  /// 실습 4 — 오류 말풍선을 지우고 같은 질문을 다시 보낸다.
  void _retry(ChatMessage errorMessage) {
    final question = errorMessage.retryText;
    if (question == null) return;
    setState(() => _messages.remove(errorMessage));
    _requestReply(question);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // 할 일 5 — Scaffold의 resizeToAvoidBottomInset(기본 true) + SafeArea로
      // 키보드가 올라와도 입력창이 가려지지 않는다.
      appBar: AppBar(
        title: const Text('AI Chat — 실습 1'),
        actions: [
          // 실습 4 — 오류 시뮬레이션 스위치 (켜면 다음 응답이 실패한다)
          IconButton(
            tooltip: _offline ? '오프라인: 응답이 실패합니다' : '온라인',
            icon: Icon(_offline ? Icons.wifi_off : Icons.wifi),
            onPressed: () => setState(() => _offline = !_offline),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // ─────────────────────────────────────────────────────────
            // ✅ 할 일 1 — 완료된 부분
            //    ListView.builder + reverse: true
            //    · reverse:true면 index 0이 화면 맨 아래(최신)다.
            //    · 그래서 _messages[length - 1 - i]로 거꾸로 꺼낸다.
            // ─────────────────────────────────────────────────────────
            Expanded(
              child: Stack(
                children: [
                  ListView.builder(
                    reverse: true,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: _messages.length + (_pending > 0 ? 1 : 0),
                    itemBuilder: (context, index) {
                      // reverse:true라서 index 0이 맨 아래 — 입력 중 점이 여기 온다.
                      if (_pending > 0 && index == 0) {
                        return const _TypingIndicator();
                      }
                      final offset = _pending > 0 ? 1 : 0;
                      final message =
                          _messages[_messages.length - 1 - (index - offset)];
                      return _Bubble(
                        message: message,
                        onRetry:
                            message.isError ? () => _retry(message) : null,
                      );
                    },
                  ),
                  // 할 일 4 — 빈 상태
                  if (_messages.isEmpty && _pending == 0)
                    const Center(child: Text('무엇이든 물어보세요')),
                ],
              ),
            ),

            // 할 일 3 — 입력창 (TextField + 전송 버튼)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                      decoration: InputDecoration(
                        hintText: '메시지를 입력하세요',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: _send,
                    icon: const Icon(Icons.send),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 말풍선 — 사용자는 오른쪽, AI는 왼쪽, 오류는 빨간 계열.
class _Bubble extends StatelessWidget {
  const _Bubble({required this.message, this.onRetry});

  final ChatMessage message;

  /// 오류 말풍선에서 "다시 시도"를 눌렀을 때.
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isUser = message.isUser;
    final isError = message.isError;

    final background = isError
        ? colorScheme.errorContainer
        : isUser
            ? colorScheme.primaryContainer
            : colorScheme.surfaceContainerHighest;
    final foreground = isError
        ? colorScheme.onErrorContainer
        : isUser
            ? colorScheme.onPrimaryContainer
            : colorScheme.onSurface;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        constraints: const BoxConstraints(maxWidth: 420),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isError) ...[
                  Icon(Icons.error_outline, size: 18, color: foreground),
                  const SizedBox(width: 6),
                ],
                Flexible(
                  child:
                      Text(message.text, style: TextStyle(color: foreground)),
                ),
              ],
            ),
            // 오류 말풍선에만 "다시 시도" 버튼
            if (isError && onRetry != null)
              TextButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh, size: 18),
                label: const Text('다시 시도'),
                style: TextButton.styleFrom(foregroundColor: foreground),
              ),
          ],
        ),
      ),
    );
  }
}

/// AI가 "입력 중"임을 보여 주는 점 3개 애니메이션.
class _TypingIndicator extends StatefulWidget {
  const _TypingIndicator();

  @override
  State<_TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<_TypingIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat();

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(14),
        ),
        child: AnimatedBuilder(
          animation: _anim,
          builder: (context, _) {
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(3, (i) {
                // 점마다 0.2씩 늦게 위아래로 움직인다.
                final t = (_anim.value - i * 0.2) % 1.0;
                final dy = -6 * (t < 0.5 ? (t * 2) : (2 - t * 2));
                return Transform.translate(
                  offset: Offset(0, dy),
                  child: Container(
                    width: 8,
                    height: 8,
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    decoration: BoxDecoration(
                      color: colorScheme.onSurfaceVariant,
                      shape: BoxShape.circle,
                    ),
                  ),
                );
              }),
            );
          },
        ),
      ),
    );
  }
}
