import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// LocalStorage acts as the app's persistent "Mock Database."
///
/// It handles:
/// - Persistent Login Sessions (Auto-login on restart).
/// - Local User Registration using JSON serialization.
/// - Simple Authentication logic without a backend.
class LocalStorage {
  // --- SESSION MANAGEMENT: Remembers who is logged in ---

  /// Stores the username of the currently logged-in user.
  static Future<void> saveUserSession(String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('currentUser', name);
  }

  /// Retrieves the stored username to check if we should skip the Login screen.
  static Future<String?> getUserSession() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('currentUser');
  }

  /// Deletes the session token during logout.
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('currentUser');
  }

  // --- MOCK DATABASE: Stores registered accounts ---

  /// Simulates a user registration by saving credentials into a local JSON map.
  static Future<bool> registerUser(
    String username,
    String email,
    String password,
  ) async {
    final prefs = await SharedPreferences.getInstance();

    // Retrieve the existing "database" string
    String? usersJson = prefs.getString('registered_users');

    // Decode the JSON string into a Map, or start fresh if empty
    Map<String, dynamic> users = usersJson != null ? jsonDecode(usersJson) : {};

    // Logic: Prevent duplicate usernames
    if (users.containsKey(username)) {
      return false; // Registration failed: Username already exists
    }

    // Encapsulate user data and save it back as a JSON string
    users[username] = {'email': email, 'password': password};
    await prefs.setString('registered_users', jsonEncode(users));

    return true; // Registration successful
  }

  /// Checks if the provided credentials match any locally stored user.
  static Future<bool> validateLogin(String username, String password) async {
    final prefs = await SharedPreferences.getInstance();
    String? usersJson = prefs.getString('registered_users');

    // Safety check: If no one has registered yet, login must fail
    if (usersJson == null) return false;

    Map<String, dynamic> users = jsonDecode(usersJson);

    // Logic: Verify username existence and password match
    if (users.containsKey(username)) {
      return users[username]['password'] == password;
    }

    return false;
  }
}
