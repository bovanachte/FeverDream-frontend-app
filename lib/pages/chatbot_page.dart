import "package:feverdream_frontend/home.dart";
import "package:feverdream_frontend/widgets/suggestion_chip.dart";
import "package:feverdream_frontend/theme/app_colors.dart";
import "package:flutter/material.dart";
import "dart:convert";
import "package:http/http.dart" as http;


/// ----------------------------------------------
/// CHATBOT PAGE  (TAB 2)
/// ----------------------------------------------

/// Helper om vanaf subpagina's terug te keren naar het juiste
/// bottom-nav-item: bouwt gewoon opnieuw een HomeScreen.
void _openRootHome(BuildContext context, {int index = 0}) {
  // Navigate to the selected tab first
  HomeScreen.navigateToTab(index);
  // Then pop back to the HomeScreen
  Navigator.of(context).popUntil((route) => route.isFirst);
}
class ChatbotPage extends StatefulWidget {
  const ChatbotPage({super.key});

  @override
  State<ChatbotPage> createState() => _ChatbotPageState();
}

class ChatMessage {
  final String text;
  final bool isUser;

  ChatMessage({required this.text, required this.isUser});
}

class _ChatbotPageState extends State<ChatbotPage> {
  final List<ChatMessage> _messages = [
    ChatMessage(
      text:
          "Hi, I'm here to assist you with managing your child's fever and seizures. How can I help today?",
      isUser: false,
    ),
  ];

  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

void _sendMessage() async {
  final text = _controller.text.trim();
  if (text.isEmpty) return;

  setState(() {
    _messages.add(ChatMessage(text: text, isUser: true));
    _controller.clear();
  });

  try {
    final uri = Uri.parse("http://10.0.2.2:8000/chat"); // adjust for device/emulator
    final response = await http.post(
      uri,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"message": text}),
    );

    String botReply = "Sorry, something went wrong.";
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      botReply = data["reply"]?.toString() ?? botReply;
    }

    setState(() {
      _messages.add(ChatMessage(text: botReply, isUser: false));
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent + 60,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  } catch (e) {
    setState(() {
      _messages.add(ChatMessage(
        text: "Error contacting server: $e",
        isUser: false,
      ));
    });
  }
}


  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return SafeArea(
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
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
            ),
          ),

          Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                itemCount: _messages.length,
                itemBuilder: (context, index) {
                  final msg = _messages[index];
                  final isUser = msg.isUser;

                  return Align(
                    alignment: isUser
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: isUser
                            ? c.buttonBlue
                            : c.cardBackground,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        msg.text,
                        style: TextStyle(
                          color: isUser ? Colors.black : c.textPrimary,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            // voorgestelde vragen (chips)
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  SuggestionChip(
                    label: "What does this temperature mean?",
                    onTap: () {
                      _controller.text =
                          "What does this temperature mean?";
                      _sendMessage();
                    },
                  ),
                  SuggestionChip(
                    label: "When to give medication?",
                    color: c.buttonPink,
                    onTap: () {
                      _controller.text = "When to give medication?";
                      _sendMessage();
                    },
                  ),
                  SuggestionChip(
                    label: "What to do after a seizure?",
                    onTap: () {
                      _controller.text = "What to do after a seizure?";
                      _sendMessage();
                    },
                  ),
                  SuggestionChip(
                    label: "Explain this graph",
                    color: c.buttonPink,
                    onTap: () {
                      _controller.text = "Explain this graph";
                      _sendMessage();
                    },
                  ),
                ],
              ),
            ),

            // input veld
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      style: TextStyle(color: c.textPrimary),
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
                            horizontal: 16, vertical: 10),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide(
                            color: c.buttonPink,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: Icon(Icons.send,
                        color: c.buttonPink),
                    onPressed: _sendMessage,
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
