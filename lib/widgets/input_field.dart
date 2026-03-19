import 'package:flutter/material.dart';

/// A reusable, styled input component for message entry.
///
/// Features:
/// - Contextual Action Menu: Clicking the [+] opens a professional bottom sheet.
/// - Adaptive Submission: Support for both button click and 'Enter' key.
/// - Modern UI: Gradient Send Button and Glassmorphism shadow effects.
class InputField extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSend;

  const InputField({super.key, required this.controller, required this.onSend});

  /// Displays a modern Action Sheet for adding attachments or special content.
  void _showAttachmentMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E293B), // Matches Slate surface
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Visual "Handle" for the bottom sheet
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),
              _buildMenuOption(
                context,
                Icons.image_rounded,
                "Photos & Videos",
                Colors.orangeAccent,
              ),
              _buildMenuOption(
                context,
                Icons.insert_drive_file_rounded,
                "Document",
                Colors.blueAccent,
              ),
              _buildMenuOption(
                context,
                Icons.poll_rounded,
                "Create a Poll",
                Colors.tealAccent,
              ),
              _buildMenuOption(
                context,
                Icons.location_on_rounded,
                "Share Location",
                Colors.redAccent,
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Helper to build consistent menu rows within the Action Sheet
  Widget _buildMenuOption(
    BuildContext context,
    IconData icon,
    String label,
    Color color,
  ) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: color, size: 22),
      ),
      title: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w500,
        ),
      ),
      onTap: () {
        Navigator.pop(context);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: Row(
        children: [
          //  ACTION BUTTON
          IconButton(
            icon: const Icon(
              Icons.add_circle_outline,
              color: Color(0xFF94A3B8),
            ),
            onPressed: () => _showAttachmentMenu(context),
            tooltip: "Add Attachment",
          ),

          Expanded(
            child: TextField(
              controller: controller,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                hintText: 'Type a message...',
                hintStyle: TextStyle(color: Color(0xFF64748B)),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(horizontal: 10),
              ),
              onSubmitted: (_) => onSend(),
            ),
          ),

          // Send Button
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  theme.colorScheme.primary,
                  theme.colorScheme.secondary,
                ],
              ),
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: const Icon(
                Icons.send_rounded,
                color: Colors.white,
                size: 20,
              ),
              onPressed: onSend,
            ),
          ),
        ],
      ),
    );
  }
}
