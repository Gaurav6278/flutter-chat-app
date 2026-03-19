import 'package:flutter/material.dart';

/// A specialized list item for displaying Teammates/Direct Messages.
///
/// Key Features:
/// - Presence Tracking: Uses a [Stack] to overlay an online status indicator.
/// - Unread Indicators: Highlights the name and displays a badge if [unreadCount] > 0.
/// - Adaptive Selection: Updates text weight and color based on the current active DM.
class UserTile extends StatelessWidget {
  final String name;
  final bool isSelected;
  final bool isOnline;
  final int unreadCount;
  final VoidCallback onTap;

  const UserTile({
    super.key,
    required this.name,
    required this.isSelected,
    required this.isOnline,
    this.unreadCount = 0, // Defaults to 0 for a clean UI
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      dense: true, // Optimizes the vertical height for a dense sidebar list
      selected: isSelected,

      // 1. LEADING: The User Avatar + Status Indicator
      leading: Stack(
        children: [
          CircleAvatar(
            radius: 14,
            backgroundColor: Colors.white10,
            child: Text(
              name[0].toUpperCase(), // Ensures the initial is always clean
              style: const TextStyle(fontSize: 12, color: Colors.white),
            ),
          ),
          // Only show the status dot if the user is online
          if (isOnline)
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: Colors.greenAccent,
                  shape: BoxShape.circle,
                  // Border creates a 'gap' effect against the sidebar background
                  border: Border.all(
                    color: const Color(0xFF0F172A),
                    width: 1.5,
                  ),
                ),
              ),
            ),
        ],
      ),

      // 2. TITLE: User Name with dynamic weighting
      title: Text(
        name,
        style: TextStyle(
          color: isSelected ? Colors.white : Colors.white70,
          // Requirement: Bold text for users with unread messages
          fontWeight: unreadCount > 0 ? FontWeight.bold : FontWeight.normal,
        ),
      ),

      // 3. TRAILING: The Notification Badge
      // Show unread message count
      trailing: unreadCount > 0
          ? Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.redAccent,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$unreadCount',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            )
          : null,
    );
  }
}
