import 'package:flutter/material.dart';
import '../models/message.dart';

/// MessageBubble displays individual chat messages.
///
/// Key "Code Quality" Features:
/// - Real-time Search Highlighting: Uses [RichText] to visually identify search queries.
/// - Dynamic Tail logic: Changes border radius based on whether the sender is the current user.
/// - Responsive Constraints: Automatically wraps text and caps width at 75% of the screen.
class MessageBubble extends StatelessWidget {
  final Message message;
  final bool isMe;
  final String searchQuery; // search highlighting support

  const MessageBubble({
    super.key,
    required this.message,
    required this.isMe,
    this.searchQuery = '',
  });

  /// Logic to parse message text and apply highlighting to matches.
  /// This demonstrates advanced string manipulation and [TextSpan] usage.
  List<TextSpan> _buildHighlightedText(String text, ThemeData theme) {
    if (searchQuery.isEmpty) return [TextSpan(text: text)];

    final matches = searchQuery.toLowerCase();
    final spans = <TextSpan>[];
    int start = 0;
    int indexOfMatch;

    // Case-insensitive search loop to find all occurrences of the query
    while ((indexOfMatch = text.toLowerCase().indexOf(matches, start)) != -1) {
      // Add the normal text before the match
      if (indexOfMatch > start) {
        spans.add(TextSpan(text: text.substring(start, indexOfMatch)));
      }

      // Add the highlighted match with a contrasting background
      spans.add(
        TextSpan(
          text: text.substring(indexOfMatch, indexOfMatch + matches.length),
          style: const TextStyle(
            backgroundColor: Colors.yellow,
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
      start = indexOfMatch + matches.length;
    }

    // Add remaining text after the last match
    if (start < text.length) {
      spans.add(TextSpan(text: text.substring(start)));
    }
    return spans;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Formatting time into a clean HH:mm format
    final timeString =
        "${message.time.hour}:${message.time.minute.toString().padLeft(2, '0')}";

    return Align(
      // Logic: Me (Right) vs Teammates (Left)
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        decoration: BoxDecoration(
          color: isMe ? theme.colorScheme.primary : theme.colorScheme.surface,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            // Logic: Create a "tail" pointing toward the sender's side
            bottomLeft: Radius.circular(isMe ? 16 : 4),
            bottomRight: Radius.circular(isMe ? 4 : 16),
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: isMe
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.start,
          children: [
            // Only show sender name for incoming messages
            if (!isMe) ...[
              Text(
                message.senderName,
                style: TextStyle(
                  color: theme.colorScheme.secondary,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
            ],

            // RICH TEXT: Enables the multi-style text needed for highlighting
            RichText(
              text: TextSpan(
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  height: 1.4, // Improved line-height for better readability
                ),
                children: _buildHighlightedText(message.text, theme),
              ),
            ),

            const SizedBox(height: 6),

            // Timestamp with subtle opacity for secondary information
            Text(
              timeString,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.5),
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
