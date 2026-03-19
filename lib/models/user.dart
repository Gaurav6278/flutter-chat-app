/// Represents a user in the workspace
///
/// Used for:
/// - Authentication (simulated)
/// - Direct messaging
/// - Display in sidebar
///
/// Includes unread count for DM notifications
class User {
  final String id;
  final String name;
  final String email;

  /// Tracks unread DM messages for this user
  int unread;

  User({
    required this.id,
    required this.name,
    required this.email,
    this.unread = 0,
  });
}
