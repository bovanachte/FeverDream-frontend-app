import "package:feverdream_frontend/home.dart";
import "package:feverdream_frontend/widgets/suggestion_chip.dart";
import "package:feverdream_frontend/theme/app_colors.dart";
import "package:flutter/material.dart";
import "dart:convert";
import "dart:async";
import "package:http/http.dart" as http;

/// ----------------------------------------------
/// CHATBOT PAGE (TAB 2)
/// ----------------------------------------------

/// Helper to return from subpages to the correct bottom-nav-item.
/// Rebuilds HomeScreen to ensure correct state.
void _openRootHome(BuildContext context, {int index = 0}) {
  HomeScreen.navigateToTab(index);
  Navigator.of(context).popUntil((route) => route.isFirst);
}

class ChatbotPage extends StatefulWidget {
  const ChatbotPage({super.key});

  @override
  State<ChatbotPage> createState() => _ChatbotPageState();
}

/// Immutable chat message model with proper equality.
class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;

  ChatMessage({
    required this.text,
    required this.isUser,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ChatMessage &&
          runtimeType == other.runtimeType &&
          text == other.text &&
          isUser == other.isUser &&
          timestamp == other.timestamp;

  @override
  int get hashCode => text.hashCode ^ isUser.hashCode ^ timestamp.hashCode;
}

class _ChatbotPageState extends State<ChatbotPage> {
  // Point this to your FastAPI chatbot endpoint
  static const String _baseUrl = "http://10.0.2.2:8000/chat";
  static const Duration _timeout = Duration(seconds: 15);

  final List<ChatMessage> _messages = [];
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  bool _isInitialized = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _initializeChat();
  }

  /// Initialize chat with welcome message
  void _initializeChat() {
    if (!_isInitialized) {
      _addMessage(
        ChatMessage(
          text:
              "Hi, I'm here to assist you with managing your child's fever and seizures. How can I help today?",
          isUser: false,
        ),
      );
      _isInitialized = true;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  /// Add message to chat with animation to bottom
  void _addMessage(ChatMessage message) {
    if (mounted) {
      setState(() => _messages.add(message));
      _scrollToBottom();
    }
  }

  /// Scroll to bottom with smooth animation
  void _scrollToBottom([Duration? duration]) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: duration ?? const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  /// Send message with proper error handling and loading states
  Future<void> _sendMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _isLoading) return;

    // Add user message immediately
    _controller.clear();
    final userMessage = ChatMessage(text: text, isUser: true);
    _addMessage(userMessage);

    setState(() => _isLoading = true);

    try {
      final response = await http
          .post(
            Uri.parse(_baseUrl),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({'message': text}),
          )
          .timeout(_timeout)
          .catchError((error) {
        throw http.ClientException('Network timeout or error: $error');
      });

      if (!mounted) return;

      String botReply;
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        botReply =
            data['reply']?.toString().trim() ?? 'No response received.';
      } else {
        botReply = 'Server error: ${response.statusCode}';
      }

      _addMessage(ChatMessage(text: botReply, isUser: false));
    } on http.ClientException {
      _addMessage(
        ChatMessage(
          text:
              'Connection failed. Please check your internet and try again.',
          isUser: false,
        ),
      );
    } on FormatException {
      _addMessage(
        ChatMessage(
          text: 'Invalid server response. Please try again.',
          isUser: false,
        ),
      );
    } catch (e) {
      _addMessage(
        ChatMessage(
          text: 'Unexpected error: $e',
          isUser: false,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  /// Handle suggestion chip tap
  void _handleSuggestion(String suggestion) {
    _controller.text = suggestion;
    _sendMessage();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);

    return SafeArea(
      child: Column(
        children: [
          // Header
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
            color: c.headerBackground,
            child: Row(
              children: [
                Icon(Icons.chat_rounded, color: c.textPrimary),
                const SizedBox(width: 8),
                Text(
                  "Chatbot",
                  style: TextStyle(
                    color: c.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 8),

          // Disclaimer
          Container(
            padding: const EdgeInsets.all(12),
            margin:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: c.cardBackground,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              "This assistant uses general guidelines and your child's data. "
              "It does not replace your doctor or emergency services.",
              style: TextStyle(
                color: c.textSecondary,
                fontSize: 11,
              ),
              strutStyle: const StrutStyle(height: 1.2),
            ),
          ),

          // Messages List
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 8,
              ),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[index];
                return _MessageBubble(
                  message: message,
                  colors: c,
                );
              },
            ),
          ),

          // Loading indicator
          if (_isLoading)
            Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 8),
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation(c.buttonPink),
                ),
              ),
            ),

          // Suggestion chips
          Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: 16, vertical: 8),
            child: Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                SuggestionChip(
                  label: "What does this temperature mean?",
                  onTap: () => _handleSuggestion(
                    "What does this temperature mean?",
                  ),
                ),
                SuggestionChip(
                  label: "When to give medication?",
                  color: c.buttonPink,
                  onTap: () => _handleSuggestion(
                    "When to give medication?",
                  ),
                ),
                SuggestionChip(
                  label: "What to do after a seizure?",
                  onTap: () => _handleSuggestion(
                    "What to do after a seizure?",
                  ),
                ),
                SuggestionChip(
                  label: "Explain this graph",
                  color: c.buttonPink,
                  onTap: () =>
                      _handleSuggestion("Explain this graph"),
                ),
              ],
            ),
          ),

          // Input field
          Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    style: TextStyle(color: c.textPrimary),
                    enabled: !_isLoading,
                    onSubmitted: (_) => _sendMessage(),
                    decoration: InputDecoration(
                      hintText: "Type your message...",
                      hintStyle: TextStyle(
                        color: c.textTertiary,
                        fontSize: 13,
                      ),
                      filled: true,
                      fillColor: c.cardBackground,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide(color: c.buttonPink),
                      ),
                      disabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: Icon(
                    _isLoading ? Icons.hourglass_empty : Icons.send,
                    color: c.buttonPink,
                  ),
                  onPressed: _isLoading ? null : _sendMessage,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 44,
                    minHeight: 44,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 4),
        ],
      ),
    );
  }
}

/// Reusable message bubble widget for better performance and testability
class _MessageBubble extends StatelessWidget {
  const _MessageBubble({
    required this.message,
    required this.colors,
  });

  final ChatMessage message;
  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment:
          message.isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        constraints: const BoxConstraints(maxWidth: 280),
        decoration: BoxDecoration(
          color:
              message.isUser ? colors.buttonBlue : colors.cardBackground,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Semantics(
          label: '${message.isUser ? 'You' : 'Assistant'}: ${message.text}',
          child: Text(
            message.text,
            style: TextStyle(
              color: message.isUser ? Colors.black : colors.textPrimary,
              fontSize: 13,
              height: 1.3,
            ),
          ),
        ),
      ),
    );
  }
}
