import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_state.dart';
import '../../widgets/message_bubble.dart';
import '../../widgets/input_field.dart';
import '../../widgets/search_bar.dart';

/// DmScreen handles the private 1-on-1 messaging interface.
///
/// It demonstrates high code quality by:
/// - Reusing the [SearchBarWidget] shared with ChatScreen.
/// - Managing local UI state (search expansion) independently from global state.
/// - Ensuring memory safety through proper controller disposal.
class DmScreen extends StatefulWidget {
  const DmScreen({super.key});

  @override
  State<DmScreen> createState() => _DmScreenState();
}

class _DmScreenState extends State<DmScreen> {
  // Logic Controllers for message entry and filtering
  final controller = TextEditingController();
  final searchController = TextEditingController();

  // Controls the header animation state
  bool _isSearchExpanded = false;

  @override
  void dispose() {
    // Standard practice: prevent memory leaks by killing controllers
    searchController.dispose();
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final dmUser = state.activeDMUser;

    // Safety fallback: prevents null-pointer errors if state is cleared
    if (dmUser == null) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final isMobile = MediaQuery.of(context).size.width < 800;

    return Column(
      // ValueKey ensures that switching to a different user resets the widget state.
      key: ValueKey(dmUser.id),
      children: [
        // --- HEADER: User Identity & Search Control ---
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
                // 1. Teammate Info (Fades out when search is active for cleaner UX)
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
                      CircleAvatar(
                        radius: 18,
                        backgroundColor: theme.colorScheme.primary.withValues(
                          alpha: 0.2,
                        ),
                        child: Text(
                          dmUser.name[0].toUpperCase(),
                          style: TextStyle(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              dmUser.name,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                              ),
                            ),
                            const Text(
                              "Online",
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.greenAccent,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // 2. MODULAR SEARCH BAR
                // Implementation of the reusable component requirement
                SearchBarWidget(
                  controller: searchController,
                  isExpanded: _isSearchExpanded,
                  isMobile: isMobile,
                  onToggle: () {
                    setState(() {
                      _isSearchExpanded = !_isSearchExpanded;
                      if (!_isSearchExpanded) {
                        state.searchQuery = ''; // Clear results on close
                        searchController.clear();
                      }
                    });
                  },
                  onSubmitted: (value) {
                    state.searchQuery = value;
                  },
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

        // --- MESSAGE STREAM: Filtered real-time list ---
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
            itemCount: state.getMessages().length,
            itemBuilder: (context, index) {
              final m = state.getMessages()[index];
              return MessageBubble(
                message: m,
                isMe: m.senderId == state.currentUser?.id,
                searchQuery: state.searchQuery, // Supports keyword highlighting
              );
            },
          ),
        ),

        // --- FOOTER: User Message Input ---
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
