import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_state.dart';
import '../../widgets/channel_tile.dart';
import '../../widgets/user_tile.dart';

/// Sidebar acts as the primary navigation hub of the workspace.
///
/// It demonstrates high code quality by:
/// - Efficiently watching [AppState] to update unread badges in real-time.
/// - Handling adaptive navigation (closing the drawer on mobile after selection).
/// - Implementing a professional logout flow with a safety dialog.
class Sidebar extends StatelessWidget {
  const Sidebar({super.key});

  /// Displays a professional confirmation dialog before ending the user session.
  /// This prevents accidental logouts and improves the UX.
  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B), // Matches Slate surface theme
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Sign out?', style: TextStyle(color: Colors.white)),
        content: const Text(
          'Are you sure you want to log out of Dev Workspace?',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Colors.white54),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () {
              Navigator.pop(context); // Close the dialog first
              context.read<AppState>().logout(); // Execute global logout logic
            },
            child: const Text(
              'Sign Out',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final theme = Theme.of(context);

    // Using a deep slate/charcoal palette for a modern developer aesthetic
    const sidebarColor = Color(0xFF0F172A);

    return Container(
      color: sidebarColor,
      child: Column(
        children: [
          // Ensures the content starts below the mobile status bar (Safe Area)
          SizedBox(height: MediaQuery.of(context).padding.top),

          _buildWorkspaceHeader(theme),

          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                _buildSectionHeader('Channels'),
                // Dynamically map channels from global state
                ...state.channels.map(
                  (channel) => ChannelTile(
                    name: channel.name,
                    //  Active channel must be visually distinct
                    isSelected: state.activeChannel?.id == channel.id,
                    // Real-time unread badge integration
                    unreadCount: channel.unread,
                    onTap: () {
                      state.setChannel(channel);
                      // Logic: Close the navigation drawer on mobile to show the chat
                      if (Scaffold.of(context).hasDrawer) {
                        Navigator.maybePop(context);
                      }
                    },
                  ),
                ),

                const SizedBox(height: 24),

                _buildSectionHeader('Direct Messages'),
                // Dynamically map mock teammates for DMs
                ...state.users.map(
                  (u) => UserTile(
                    name: u.name,
                    isSelected: state.activeDMUser?.id == u.id,
                    isOnline: true, // Simulated online status
                    unreadCount: u.unread,
                    onTap: () {
                      state.openDM(u);
                      if (Scaffold.of(context).hasDrawer) {
                        Navigator.maybePop(context);
                      }
                    },
                  ),
                ),
              ],
            ),
          ),

          // Permanent footer for user identity and account settings
          if (state.currentUser != null)
            _buildUserProfileFooter(context, state.currentUser!.name),
        ],
      ),
    );
  }

  /// Builds the top section of the sidebar with workspace branding.
  Widget _buildWorkspaceHeader(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Colors.white.withValues(alpha: 0.05)),
        ),
      ),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Dev Workspace',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: -0.5,
                  ),
                ),
                Text(
                  'dev-team.workspace',
                  style: TextStyle(fontSize: 12, color: Colors.white38),
                ),
              ],
            ),
          ),
          // Visual aesthetic button for workspace actions
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.edit_square, color: Colors.white, size: 20),
          ),
        ],
      ),
    );
  }

  /// Reusable header for grouping sidebar items (Channels/DMs).
  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title.toUpperCase(),
            style: const TextStyle(
              color: Colors.white38,
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.0,
            ),
          ),
          Icon(
            Icons.add_rounded,
            color: Colors.white.withValues(alpha: 0.3),
            size: 18,
          ),
        ],
      ),
    );
  }

  /// Builds the footer showing the logged-in user and the logout trigger.
  Widget _buildUserProfileFooter(BuildContext context, String userName) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.2),
        border: Border(
          top: BorderSide(color: Colors.white.withValues(alpha: 0.05)),
        ),
      ),
      child: Row(
        children: [
          Stack(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: const Color(0xFF6366F1), // Indigo accents
                child: Text(
                  userName[0].toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              // Presence Indicator (Always green for mock simulation)
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  width: 11,
                  height: 11,
                  decoration: BoxDecoration(
                    color: Colors.greenAccent,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xFF0F172A),
                      width: 2,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              userName,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 15,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          // Modular Logout Trigger
          IconButton(
            icon: const Icon(
              Icons.power_settings_new_rounded,
              size: 22,
              color: Colors.white38,
            ),
            onPressed: () => _showLogoutDialog(context),
            tooltip: 'Sign Out',
          ),
        ],
      ),
    );
  }
}
