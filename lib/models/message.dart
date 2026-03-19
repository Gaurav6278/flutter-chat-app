/// Represents a single message in either a channel or DM
///
/// This model is reusable across:
/// - Channels
/// - Direct Messages
///
/// Designed to support UI features like:
/// - Sender identification
/// - Timestamp display
/// - Search filtering
class Message {
  final String id;

  /// ID of sender (used for logic: isMe / others)
  final String senderId;

  /// Display name of sender (for UI)
  final String senderName;

  /// Actual message content
  final String text;

  /// Timestamp used for ordering + display
  final DateTime time;

  Message({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.text,
    required this.time,
  });
}
