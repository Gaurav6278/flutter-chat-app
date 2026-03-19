import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_state.dart';
import '../../widgets/message_bubble.dart';
import '../../widgets/input_field.dart';
import '../../widgets/search_bar.dart';

/// ChatScreen handles the primary messaging interface for Workspace Channels.
///
/// It utilizes:
/// - Provider for reactive state management.
/// - A custom Animated SearchBar for message filtering.
/// - ValueKey to ensure state isolation between different channels.
class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  // Logic Controllers for message input and search queries
  final controller = TextEditingController();
  final searchController = TextEditingController();

  // Local UI state to manage header transitions
  bool _isSearchExpanded = false;

  @override
  void dispose() {
    // Crucial: Cleaning up controllers to prevent memory leaks
    searchController.dispose();
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final channel = state.activeChannel;

    // Safety check: Avoid rendering if no channel is selected
    if (channel == null) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final isMobile = MediaQuery.of(context).size.width < 800;

    return Column(
      // ValueKey forces the entire widget tree to reset when the channel ID changes.
      // This automatically clears old search results and input text.
      key: ValueKey(channel.id),
      children: [
        // --- HEADER: Custom Navigation & Search ---
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: isMobile ? 12 : 24,
            vertical: 12,
          ),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface.withValues(alpha: 0.98),
            border: Border(
              bottom: BorderSide(color: Colors.white.withValues(alpha: 0.05)),
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: Stack(
              alignment: Alignment.centerRight,
              children: [
                // 1. Channel Metadata (Fades out during active search)
                AnimatedOpacity(
                  duration: const Duration(milliseconds: 200),
                  opacity: _isSearchExpanded ? 0 : 1,
                  child: Row(
                    children: [
                      if (isMobile)
                        IconButton(
                          constraints: const BoxConstraints(maxWidth: 40),
                          icon: const Icon(Icons.menu, color: Colors.white),
                          onPressed: () => Scaffold.of(context).openDrawer(),
                        ),
                      const Icon(Icons.tag, color: Colors.grey, size: 22),
                      const SizedBox(width: 8),
                      Text(
                        channel.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),

                // 2. REUSABLE SEARCH COMPONENT
                // Encapsulates animation logic to keep the screen file clean.
                SearchBarWidget(
                  controller: searchController,
                  isExpanded: _isSearchExpanded,
                  isMobile: isMobile,
                  onToggle: () {
                    setState(() {
                      _isSearchExpanded = !_isSearchExpanded;
                      if (!_isSearchExpanded) {
                        // Clear global search state when closing the bar
                        state.searchQuery = '';
                        searchController.clear();
                      }
                    });
                  },
                  onSubmitted: (value) => state.searchQuery = value,
                  onClear: () {
                    setState(() {
                      searchController.clear();
                      state.searchQuery = '';
                    });
                  },
                ),
              ],
            ),
          ),
        ),

        // --- BODY: Message Stream ---
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
            // getMessages() handles both full list and search-filtered results
            itemCount: state.getMessages().length,
            itemBuilder: (context, index) {
              final m = state.getMessages()[index];
              return MessageBubble(
                message: m,
                isMe: m.senderId == state.currentUser?.id,
                searchQuery:
                    state.searchQuery, // Passes query for text highlighting
              );
            },
          ),
        ),

        // --- FOOTER: User Input Area ---
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: InputField(
              controller: controller,
              onSend: () {
                if (controller.text.trim().isNotEmpty) {
                  state.sendMessage(controller.text);
                  controller.clear();
                }
              },
            ),
          ),
        ),
      ],
    );
  }
}
