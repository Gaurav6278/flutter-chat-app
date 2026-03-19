import 'package:flutter/material.dart';

/// A professional, animated search bar component.
///
/// Key "Code Quality" features:
/// - Adaptive Width: Expands differently on Mobile vs Desktop to prevent overflow.
/// - Explicit UX: Uses [TextInputAction.search] to change the keyboard's 'Enter' key to a 'Search' icon.
/// - Clean State: Communicates via callbacks ([onToggle], [onSubmitted]) to keep logic separated from UI.
class SearchBarWidget extends StatelessWidget {
  final TextEditingController controller;
  final bool isExpanded;
  final VoidCallback onToggle;
  final Function(String) onSubmitted;
  final VoidCallback onClear;
  final bool isMobile;

  const SearchBarWidget({
    super.key,
    required this.controller,
    required this.isExpanded,
    required this.onToggle,
    required this.onSubmitted,
    required this.onClear,
    required this.isMobile,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // 1. ANIMATED CONTAINER: Handles the smooth width expansion
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      // Curves.fastOutSlowIn provides a high-end, elastic feel to the animation
      curve: Curves.fastOutSlowIn,

      // LOGIC: On mobile, take full width. On desktop, cap it at 300px.
      width: isExpanded
          ? (isMobile ? MediaQuery.of(context).size.width - 32 : 300)
          : 42, // Collapsed size just fits the icon
      height: 42,
      decoration: BoxDecoration(
        color: isExpanded
            ? Colors.white.withValues(alpha: 0.1) // Glassmorphism style
            : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 2. TOGGLE BUTTON: Switches between Search and 'Close' (iOS style arrow)
            SizedBox(
              width: 42,
              child: IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                icon: Icon(
                  isExpanded ? Icons.arrow_forward_ios : Icons.search,
                  color: isExpanded
                      ? theme.colorScheme.primary
                      : Colors.white70,
                  size: 18,
                ),
                onPressed: onToggle,
              ),
            ),

            // 3. TEXT INPUT: Only rendered when expanded to save resources
            if (isExpanded)
              Expanded(
                child: TextField(
                  controller: controller,
                  autofocus: true, // Focuses automatically when the bar opens
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                  cursorColor: theme.colorScheme.primary,

                  // UX: Tells the mobile keyboard to show a "Search" button
                  textInputAction: TextInputAction.search,
                  onSubmitted: onSubmitted,

                  decoration: const InputDecoration(
                    hintText: 'Press Enter to search...',
                    hintStyle: TextStyle(color: Colors.white30),
                    border: InputBorder.none,
                    isDense: true, // Minimizes internal padding
                  ),
                ),
              ),

            // 4. CLEAR BUTTON: Contextual visibility (only shows if there is text)
            if (isExpanded && controller.text.isNotEmpty)
              SizedBox(
                width: 36,
                child: IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  icon: const Icon(
                    Icons.close,
                    size: 16,
                    color: Colors.white30,
                  ),
                  onPressed: onClear,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
