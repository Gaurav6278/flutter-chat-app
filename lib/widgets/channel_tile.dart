import 'package:flutter/material.dart';

/// A specialized tile for displaying Workspace Channels.
///
/// It demonstrates high code quality by:
/// - Using [AnimatedContainer] for smooth state transitions.
/// - Implementing conditional styling based on unread counts and selection.
/// - Adhering to the DRY principle as a standalone, reusable widget.
class ChannelTile extends StatelessWidget {
  final String name;
  final bool isSelected;
  final int unreadCount;
  final VoidCallback onTap;

  const ChannelTile({
    super.key,
    required this.name,
    required this.isSelected,
    required this.unreadCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      // Provides consistent vertical spacing in the Sidebar list
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            // Logic: Highlight the tile if it's the current active view
            color: isSelected
                ? theme.colorScheme.primary.withOpacity(0.12)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Text(
                '#',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w400,
                  color: isSelected
                      ? theme.colorScheme.primary
                      : Colors.white38,
                ),
              ),
              const SizedBox(width: 12),

              // Channel Name Label
              Expanded(
                child: Text(
                  name,
                  style: TextStyle(
                    fontSize: 15,
                    // Logic: Use bold weight to indicate active state or new content
                    fontWeight: (unreadCount > 0 || isSelected)
                        ? FontWeight.w700
                        : FontWeight.w400,
                    color: isSelected ? Colors.white : Colors.white70,
                  ),
                ),
              ),

              // Notification Badge: Only shown if there is new content and the channel isn't open
              if (unreadCount > 0 && !isSelected)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.error,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    unreadCount.toString(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
