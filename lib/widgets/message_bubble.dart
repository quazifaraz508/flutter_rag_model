import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../models/message.dart';
import '../models/reference.dart';
import '../providers/chat_provider.dart';

class MessageBubble extends StatelessWidget {
  final Message message;

  const MessageBubble({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    final isBot = message.role == MessageRole.bot;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        mainAxisAlignment: isBot ? MainAxisAlignment.start : MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Flexible(
            child: Column(
              crossAxisAlignment: isBot ? CrossAxisAlignment.start : CrossAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.all(16.0),
                  constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.85),
                  decoration: BoxDecoration(
                    color: isBot 
                        ? (isDark ? Colors.grey[800] : Colors.white)
                        : Colors.deepPurple[600],
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(16),
                      topRight: const Radius.circular(16),
                      bottomLeft: isBot ? Radius.zero : const Radius.circular(16),
                      bottomRight: isBot ? const Radius.circular(16) : Radius.zero,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 5,
                        offset: const Offset(0, 2),
                      )
                    ],
                    border: isBot 
                      ? Border.all(color: isDark ? Colors.grey[700]! : Colors.grey[200]!)
                      : null,
                  ),
                  child: message.isThinking && message.content.isEmpty
                      ? const ThinkingIndicator()
                      : MarkdownBody(
                          data: message.content,
                          styleSheet: MarkdownStyleSheet(
                            p: TextStyle(
                              color: isBot 
                                ? (isDark ? Colors.grey[100] : Colors.grey[800])
                                : Colors.white,
                              fontSize: 15,
                            ),
                          ),
                          selectable: true,
                        ),
                ),
                
                // References
                if (isBot && message.references.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: message.references.map((ref) => ReferenceChip(reference: ref)).toList(),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ReferenceChip extends StatelessWidget {
  final Reference reference;

  const ReferenceChip({super.key, required this.reference});

  @override
  Widget build(BuildContext context) {
    final chatProvider = Provider.of<ChatProvider>(context, listen: false);
    
    return ActionChip(
      avatar: const Icon(LucideIcons.fileText, size: 14, color: Colors.deepPurple),
      label: Text(
        "${reference.pdfName} (p.${reference.pageNumber})",
        style: const TextStyle(fontSize: 12, color: Colors.deepPurple),
      ),
      backgroundColor: Colors.white,
      side: BorderSide(color: Colors.deepPurple.shade100),
      shape: const StadiumBorder(),
      onPressed: () {
        chatProvider.selectReference(reference);
      },
    );
  }
}

class ThinkingIndicator extends StatelessWidget {
  const ThinkingIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _dot(0),
        const SizedBox(width: 4),
        _dot(1),
        const SizedBox(width: 4),
        _dot(2),
      ],
    );
  }

  Widget _dot(int delay) {
    return Container(
      width: 6,
      height: 6,
      decoration: const BoxDecoration(
        color: Colors.deepPurple, // Or purple 400
        shape: BoxShape.circle,
      ),
    );
  }
  // Note: Actual animation requires State/AnimationController. 
  // For simplicity, static dots or standard CircularProgressIndicator is easier, 
  // but let's stick to static for this MVP step.
}
