import 'message.dart';

/// Represents a workspace channel (e.g., #general, #random)
///
/// This model holds:
/// - Channel identity (id, name)
/// - Messages inside the channel
/// - Unread count for notification badges
///
/// Note:
/// unread is mutable because it changes dynamically
/// when new messages arrive or when user reads them.
class Channel {
  final String id;
  final String name;

  /// List of messages in this channel
  final List<Message> messages;

  /// Tracks unread messages for UI badge display
  int unread;

  Channel({
    required this.id,
    required this.name,
    this.messages = const [],
    this.unread = 0,
  });
}
