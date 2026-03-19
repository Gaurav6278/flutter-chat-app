import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:provider/provider.dart';
import '../../providers/app_state.dart';
import 'sidebar.dart';
import 'chat_screen.dart';
import 'dm_screen.dart';

/// The primary shell of the application.
///
/// It acts as a Layout Controller that:
/// - Toggles between Mobile (Drawer) and Desktop (Sidebar) layouts.
/// - Manages smooth transitions between different chat contexts.
/// - Provides a high-end "Empty State" when no conversation is active.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final theme = Theme.of(context);

    // UI Breakpoint: Standard tablet/desktop width
    final isMobile = MediaQuery.of(context).size.width < 800;

    // Logic to determine which "Module" to mount in the main view
    Widget activeContent;
    if (state.activeChannel != null) {
      activeContent = const ChatScreen(key: ValueKey('chat'));
    } else if (state.activeDMUser != null) {
      activeContent = const DmScreen(key: ValueKey('dm'));
    } else {
      activeContent = const _EmptyStateScreen(key: ValueKey('empty'));
    }

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,

      //  Mobile Sidebar as a slide-out drawer
      drawer: isMobile ? const Drawer(width: 300, child: Sidebar()) : null,

      body: Row(
        children: [
          // Desktop Sidebar as a persistent column
          if (!isMobile) const Expanded(flex: 3, child: Sidebar()),

          // Design: Ultra-subtle vertical divider for workspace depth
          if (!isMobile)
            Container(width: 1, color: Colors.white.withValues(alpha: 0.05)),

          // MAIN VIEWPORT: Uses AnimatedSwitcher for "SPA-like" transitions
          Expanded(
            flex: 8,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (Widget child, Animation<double> animation) {
                // Combines Fade and a subtle Slide effect for premium feel
                return FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(
                        0.01,
                        0,
                      ), // Slight nudge from the right
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                );
              },
              child: activeContent,
            ),
          ),
        ],
      ),
    );
  }
}

/// A modern, branded landing screen shown when no channel or DM is selected.
class _EmptyStateScreen extends StatelessWidget {
  const _EmptyStateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isMobile = MediaQuery.of(context).size.width < 800;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        // Design: Soft atmospheric glow to reduce eye strain in dark mode
        gradient: RadialGradient(
          center: Alignment.center,
          radius: 0.7,
          colors: [
            theme.colorScheme.primary.withValues(alpha: 0.05),
            Colors.transparent,
          ],
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: theme.colorScheme.surface,
              boxShadow: [
                BoxShadow(
                  color: theme.colorScheme.primary.withValues(alpha: 0.1),
                  blurRadius: 50,
                  spreadRadius: 10,
                ),
              ],
              border: Border.all(
                color: theme.colorScheme.primary.withValues(alpha: 0.2),
                width: 2,
              ),
            ),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [
                    theme.colorScheme.primary,
                    theme.colorScheme.secondary,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: const Icon(
                Icons.forum_rounded,
                size: 56,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 40),

          // Core Call-to-Action Messaging
          const Text(
            'Ready to collaborate?',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Select a channel or teammate to start the conversation.',
            style: TextStyle(fontSize: 16, color: Colors.grey.shade500),
            textAlign: TextAlign.center,
          ),

          // UX: Helpful action button for mobile users who might miss the Sidebar
          if (isMobile) ...[
            const SizedBox(height: 50),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.colorScheme.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 18,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 10,
                shadowColor: theme.colorScheme.primary.withValues(alpha: 0.4),
              ),
              icon: const Icon(Icons.menu_open_rounded),
              label: const Text(
                "Explore Channels",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              onPressed: () => Scaffold.of(context).openDrawer(),
            ),
          ],
        ],
      ),
    );
  }
}
