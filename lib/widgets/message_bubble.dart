import "package:feverdream_frontend/models/chat_message.dart";
import "package:feverdream_frontend/pages/chatbot_page.dart";
import "package:feverdream_frontend/theme/app_colors.dart";
import "package:flutter/material.dart";
import "package:flutter_markdown_plus/flutter_markdown_plus.dart";
/// Reusable message bubble widget for better performance and testability
class MessageBubble extends StatelessWidget {
  const MessageBubble({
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
          child: message.isUser
              ? Text(
                  message.text,
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 13,
                    height: 1.3,
                  ),
                )
              : MarkdownBody(
                  data: message.text,
                  styleSheet: MarkdownStyleSheet(
                    p: TextStyle(
                      color: colors.textPrimary,
                      fontSize: 13,
                      height: 1.3,
                    ),
                    strong: TextStyle(
                      color: colors.textPrimary,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                    em: TextStyle(
                      color: colors.textPrimary,
                      fontSize: 13,
                      fontStyle: FontStyle.italic,
                    ),
                    code: TextStyle(
                      color: colors.textPrimary,
                      fontSize: 12,
                      backgroundColor: Colors.black26,
                    ),
                    listBullet: TextStyle(
                      color: colors.textPrimary,
                      fontSize: 13,
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}
