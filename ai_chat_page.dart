import 'package:flutter/material.dart';

import '../products/product_model.dart';
import 'realtime_ai_service.dart';

class AIChatPage extends StatefulWidget {
  const AIChatPage({super.key, this.selectedProduct});

  final Product? selectedProduct;

  @override
  State<AIChatPage> createState() => _AIChatPageState();
}

class _AIChatPageState extends State<AIChatPage> {
  final _inputController = TextEditingController();
  final _scrollController = ScrollController();
  final _service = RealtimeAIService();
  final List<_ChatMessage> _messages = [];
  bool _isGenerating = false;

  @override
  void initState() {
    super.initState();
    final selected = widget.selectedProduct?.name;
    _messages.add(
      _ChatMessage(
        text: selected == null
            ? 'Hi, I am your ShopSphere AI assistant. Ask me any question.'
            : 'Hi, I am your ShopSphere AI assistant. You selected "$selected". Ask anything, including product doubts.',
        isUser: false,
      ),
    );

    if (!_service.isConfigured) {
      _messages.add(
        const _ChatMessage(
          text:
              'Setup needed: run the app with --dart-define=OPENAI_API_KEY=your_key to enable real-time AI responses.',
          isUser: false,
        ),
      );
    }
  }

  @override
  void dispose() {
    _service.dispose();
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage([String? quickText]) async {
    if (_isGenerating) {
      return;
    }

    final text = (quickText ?? _inputController.text).trim();
    if (text.isEmpty) {
      return;
    }
    _inputController.clear();

    setState(() {
      _messages.add(_ChatMessage(text: text, isUser: true));
      _messages.add(_ChatMessage(text: '', isUser: false, isStreaming: true));
      _isGenerating = true;
    });
    _scrollToBottom();

    try {
      final history = _messages
          .where((m) => !m.isStreaming && m.text.trim().isNotEmpty)
          .map((m) => ChatTurn(
                role: m.isUser ? 'user' : 'assistant',
                content: m.text,
              ))
          .toList();

      await for (final chunk in _service.streamAnswer(
        history: history,
        selectedProduct: widget.selectedProduct,
      )) {
        if (!mounted) {
          return;
        }
        setState(() {
          final lastIndex = _messages.length - 1;
          final current = _messages[lastIndex];
          _messages[lastIndex] = current.copyWith(text: current.text + chunk);
        });
        _scrollToBottom();
      }

      if (!mounted) {
        return;
      }
      setState(() {
        final lastIndex = _messages.length - 1;
        _messages[lastIndex] =
            _messages[lastIndex].copyWith(isStreaming: false);
        _isGenerating = false;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        final lastIndex = _messages.length - 1;
        _messages[lastIndex] = _messages[lastIndex].copyWith(
          text: 'Error: $error',
          isStreaming: false,
        );
        _isGenerating = false;
      });
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.selectedProduct;
    final title = product == null ? 'AI Assistant' : 'AI for ${product.name}';

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Column(
        children: [
          if (product != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              color: Colors.teal.withValues(alpha: 0.08),
              child: Text(
                'Asking about: ${product.name} (${product.category ?? 'General'})',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _QuickAskChip(
                  text: 'Explain quantum computing simply',
                  onTap: _sendMessage,
                ),
                _QuickAskChip(
                  text: 'Write a polite leave email',
                  onTap: _sendMessage,
                ),
                _QuickAskChip(
                  text: 'Compare iPhone vs Android',
                  onTap: _sendMessage,
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(12),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[index];
                final bubbleColor =
                    message.isUser ? Colors.teal : Colors.grey.shade200;
                final textColor =
                    message.isUser ? Colors.white : Colors.black87;
                final align = message.isUser
                    ? Alignment.centerRight
                    : Alignment.centerLeft;

                return Align(
                  alignment: align,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    constraints: const BoxConstraints(maxWidth: 320),
                    decoration: BoxDecoration(
                      color: bubbleColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      message.isStreaming && message.text.isEmpty
                          ? 'Thinking...'
                          : message.text,
                      style: TextStyle(color: textColor, height: 1.35),
                    ),
                  ),
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _inputController,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _sendMessage(),
                      enabled: !_isGenerating,
                      decoration: InputDecoration(
                        hintText: 'Ask anything...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: _isGenerating ? null : _sendMessage,
                    icon: const Icon(Icons.send),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickAskChip extends StatelessWidget {
  const _QuickAskChip({
    required this.text,
    required this.onTap,
  });

  final String text;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      label: Text(text),
      onPressed: () => onTap(text),
    );
  }
}

class _ChatMessage {
  const _ChatMessage({
    required this.text,
    required this.isUser,
    this.isStreaming = false,
  });

  final String text;
  final bool isUser;
  final bool isStreaming;

  _ChatMessage copyWith({
    String? text,
    bool? isUser,
    bool? isStreaming,
  }) {
    return _ChatMessage(
      text: text ?? this.text,
      isUser: isUser ?? this.isUser,
      isStreaming: isStreaming ?? this.isStreaming,
    );
  }
}
