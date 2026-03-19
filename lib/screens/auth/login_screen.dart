import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:provider/provider.dart';
import '../../providers/app_state.dart';
import 'signup_screen.dart';

/// The primary authentication gateway for the application.
///
/// This screen implements:
/// - Reactive state management via [Provider].
/// - Form validation and real-time error clearing.
/// - A modern "Glassmorphism" UI using [BackdropFilter].
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // Logic Controllers: Managing user input for username and password
  final controller = TextEditingController();
  final passwordController = TextEditingController();

  String error = '';
  String successMessage = '';
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    // UX optimization: Clear error indicators immediately when the user starts re-typing
    controller.addListener(_clearErrorOnType);
    passwordController.addListener(_clearErrorOnType);
  }

  @override
  void dispose() {
    // Memory Safety: Dispose controllers to prevent resource leaks during screen transitions
    controller.dispose();
    passwordController.dispose();
    super.dispose();
  }

  /// Removes error/success messages from the UI as soon as the user interacts with the fields
  void _clearErrorOnType() {
    if (error.isNotEmpty || successMessage.isNotEmpty) {
      setState(() {
        error = '';
        successMessage = '';
      });
    }
  }

  /// Resets the form fields and local error state
  void _clearFields() {
    setState(() {
      controller.clear();
      passwordController.clear();
      error = '';
      successMessage = '';
    });
  }

  /// Orchestrates the login process by communicating with the [AppState] provider
  Future<void> _handleLogin() async {
    setState(() {
      error = '';
      successMessage = '';
    });

    // Basic Validation: Prevent empty submissions before hitting the logic layer
    if (controller.text.isEmpty || passwordController.text.isEmpty) {
      setState(() => error = 'Please enter credentials.');
      return;
    }

    setState(() => isLoading = true);

    // Call global Auth logic
    String? result = await context.read<AppState>().login(
      controller.text.trim(),
      passwordController.text,
    );

    // Context Safety: Ensure the widget is still active before updating the state
    if (mounted) {
      setState(() => isLoading = false);

      if (result != null) {
        setState(() => error = result);
      } else {
        // Success Feedback: Using a floating SnackBar for a modern toast notification
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: const [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 12),
                Text('Login Successful! Welcome back.'),
              ],
            ),
            backgroundColor: Colors.green.shade700,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: Stack(
        children: [
          // 1. AMBIENT BACKGROUND: Large blurred orbs to provide depth
          Positioned(
            top: -100,
            left: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: theme.colorScheme.primary.withOpacity(0.3),
              ),
            ),
          ),
          Positioned(
            bottom: -150,
            right: -50,
            child: Container(
              width: 400,
              height: 400,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: theme.colorScheme.secondary.withOpacity(0.2),
              ),
            ),
          ),

          // 2. GLASS EFFECT: High-sigma blur creates the frosted glass look
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 80, sigmaY: 80),
              child: const SizedBox(),
            ),
          ),

          // 3. INTERACTIVE LAYER: Scrollable form to prevent overflows on small devices
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: Container(
                  padding: const EdgeInsets.all(40.0),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface.withOpacity(0.8),
                    borderRadius: BorderRadius.circular(32),
                    border: Border.all(color: Colors.white.withOpacity(0.1)),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildLogo(theme),
                      const SizedBox(height: 24),
                      const Text(
                        'Welcome Back',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 40),

                      _buildTextField(
                        controller,
                        'Username',
                        Icons.person_outline,
                        theme,
                      ),
                      const SizedBox(height: 16),
                      _buildTextField(
                        passwordController,
                        'Password',
                        Icons.lock_outline,
                        theme,
                        isPassword: true,
                      ),

                      // Contextual Messaging: Displays error or success states within the card
                      if (successMessage.isNotEmpty)
                        _buildMessage(successMessage, Colors.greenAccent),
                      if (error.isNotEmpty)
                        _buildMessage(error, theme.colorScheme.error),

                      const SizedBox(height: 32),
                      _buildLoginButton(theme),

                      const SizedBox(height: 16),
                      TextButton(
                        onPressed: () {
                          _clearFields(); // UX: Reset the current form before switching contexts
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const SignupScreen(),
                            ),
                          );
                        },
                        child: Text(
                          'Create an account',
                          style: TextStyle(color: theme.colorScheme.primary),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Builds a programmatic branded logo with a gradient background
  Widget _buildLogo(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [theme.colorScheme.primary, theme.colorScheme.secondary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      // Icon is used here to ensure maximum resolution and consistency across all screen densities
      child: const Icon(Icons.forum_rounded, size: 40, color: Colors.white),
    );
  }

  /// Reusable helper for form feedback text
  Widget _buildMessage(String text, Color color) {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Text(
        text,
        style: TextStyle(color: color, fontWeight: FontWeight.bold),
        textAlign: TextAlign.center,
      ),
    );
  }

  /// The main action button with integrated loading state
  Widget _buildLoginButton(ThemeData theme) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: theme.colorScheme.primary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        onPressed: isLoading ? null : _handleLogin,
        child: isLoading
            ? const CircularProgressIndicator(color: Colors.white)
            : const Text(
                'Log In',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
      ),
    );
  }

  /// Styled TextField component ensuring consistent UI design across the Auth flow
  Widget _buildTextField(
    TextEditingController controller,
    String hint,
    IconData icon,
    ThemeData theme, {
    bool isPassword = false,
  }) {
    return TextField(
      controller: controller,
      obscureText: isPassword,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, color: Colors.grey),
        filled: true,
        fillColor: theme.scaffoldBackgroundColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: theme.colorScheme.primary, width: 2),
        ),
      ),
    );
  }
}
