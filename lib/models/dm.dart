import 'message.dart';

/// Represents a Direct Message (DM) conversation between users
///
/// Each DM is uniquely identified by the userId of the other user.
/// Stores a list of messages exchanged in this private chat.
class DM {
  /// The user this DM is associated with
  String userId;

  /// Messages exchanged in this DM thread
  List<Message> messages;

  DM({required this.userId, required this.messages});
}
