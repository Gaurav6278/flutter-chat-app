import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:provider/provider.dart';
import '../../providers/app_state.dart';

/// SignupScreen handles the registration of new users.
///
/// Key implementation details:
/// - Client-side validation for email formats and password length.
/// - Integrated with AppState to handle account creation logic.
/// - Glassmorphism UI to match the LoginScreen aesthetic.
class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  // Logic Controllers for registration inputs
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  String error = '';
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    // Reactive listeners to hide error messages as the user starts correcting them
    nameController.addListener(_onType);
    emailController.addListener(_onType);
    passwordController.addListener(_onType);
  }

  @override
  void dispose() {
    // Memory cleanup: Always dispose controllers when the widget is destroyed
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void _onType() {
    if (error.isNotEmpty) {
      setState(() => error = '');
    }
  }

  /// Helper for basic Email format validation
  bool _isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  /// Validates local inputs before sending data to the Provider/Storage
  Future<void> _handleSignup() async {
    setState(() => error = '');

    // 1. Mandatory Field Check
    if (nameController.text.isEmpty ||
        emailController.text.isEmpty ||
        passwordController.text.isEmpty) {
      setState(() => error = 'All fields are required.');
      return;
    }

    // 2. Format Validation
    if (!_isValidEmail(emailController.text.trim())) {
      setState(() => error = 'Please enter a valid email address.');
      return;
    }

    // 3. Security Check (Minimum length)
    if (passwordController.text.length < 6) {
      setState(() => error = 'Password must be at least 6 characters.');
      return;
    }

    setState(() => isLoading = true);

    // Communicate with AppState to register the user locally
    String? result = await context.read<AppState>().register(
      nameController.text.trim(),
      emailController.text.trim(),
      passwordController.text,
    );

    if (mounted) {
      setState(() => isLoading = false);
      if (result == null) {
        // SUCCESS FEEDBACK: Matches the Login screen Snackbar for UI consistency
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: const [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 12),
                Text('Account created! Please log in.'),
              ],
            ),
            backgroundColor: Colors.green.shade700,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            duration: const Duration(seconds: 3),
          ),
        );

        Navigator.pop(context); // Return user to the Login screen
      } else {
        setState(() => error = result);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0),
      body: Stack(
        children: [
          // 1. VISUAL DEPTH: Ambient glowing orbs (Secondary color focus for Signup)
          Positioned(
            top: -50,
            right: -100,
            child: Container(
              width: 350,
              height: 350,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: theme.colorScheme.secondary.withOpacity(0.25),
              ),
            ),
          ),
          Positioned(
            bottom: -100,
            left: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: theme.colorScheme.primary.withOpacity(0.2),
              ),
            ),
          ),
          // 2. FROSTED GLASS EFFECT
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 80, sigmaY: 80),
              child: const SizedBox(),
            ),
          ),

          // 3. FORM CONTAINER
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
                        'Create Account',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 40),

                      _buildTextField(
                        nameController,
                        'Username',
                        Icons.person_outline,
                        theme,
                      ),
                      const SizedBox(height: 16),
                      _buildTextField(
                        emailController,
                        'Email',
                        Icons.email_outlined,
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

                      // Dynamic Error Message Display
                      if (error.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 16),
                          child: Text(
                            error,
                            style: TextStyle(
                              color: theme.colorScheme.error,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),

                      const SizedBox(height: 32),
                      _buildSignupButton(theme),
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

  /// Builds a programmatic branded logo with a gradient background, matching the LoginScreen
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
      // Icon ensures resolution consistency without external assets
      child: const Icon(Icons.forum_rounded, size: 40, color: Colors.white),
    );
  }

  /// The primary registration trigger with a reactive loading state
  Widget _buildSignupButton(ThemeData theme) {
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
        onPressed: isLoading ? null : _handleSignup,
        child: isLoading
            ? const CircularProgressIndicator(color: Colors.white)
            : const Text(
                'Sign Up',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
      ),
    );
  }

  /// Reusable Input Field for the Signup form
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
