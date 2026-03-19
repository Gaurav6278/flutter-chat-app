// ================= providers/app_state.dart (REVIEWED + HUMANIZED COMMENTS) =================

import 'package:flutter/material.dart';
import 'dart:async';
import '../models/user.dart';
import '../models/channel.dart';
import '../models/message.dart';
import '../models/dm.dart';
import '../services/local_storage.dart';

/// AppState is the single source of truth for the app.
///
/// It keeps UI simple by centralizing:
/// - Auth/session
/// - Channels + DMs data
/// - Active view (channel or DM)
/// - Search filtering
/// - Simulated real-time behaviour (replies + traffic)
class AppState extends ChangeNotifier {
  User? currentUser;

  // Used only for demo: periodically injects messages to mimic activity
  Timer? _mockTrafficTimer;

  // Mock teammates available for DMs
  List<User> users = [
    User(id: '2', name: 'Alice Smith', email: 'alice@workspace.com'),
    User(id: '3', name: 'Bob Johnson', email: 'bob@devteam.io'),
    User(id: '4', name: 'Charlie Dev', email: 'charlie@codehub.com'),
  ];

  // Workspace data
  List<Channel> channels = [];
  List<DM> dms = [];

  // UI state (only one is active at a time)
  Channel? activeChannel;
  User? activeDMUser;

  // Search text used to filter visible messages
  String searchQuery = '';

  AppState() {
    _initMockData();
    loadUser();
  }

  /// Seeds initial data so the app has content on first launch
  void _initMockData() {
    channels = [
      Channel(
        id: '1',
        name: 'general',
        unread: 5,
        messages: [
          Message(
            id: 'm1',
            senderId: '2',
            senderName: 'Alice Smith',
            text: 'Team, check the docs.',
            time: DateTime.now().subtract(const Duration(hours: 5)),
          ),
          Message(
            id: 'm2',
            senderId: '3',
            senderName: 'Bob Johnson',
            text: 'I updated the slides.',
            time: DateTime.now().subtract(const Duration(hours: 4)),
          ),
          Message(
            id: 'm3',
            senderId: '4',
            senderName: 'Charlie Dev',
            text: 'Recording the session now.',
            time: DateTime.now().subtract(const Duration(hours: 3)),
          ),
          Message(
            id: 'm4',
            senderId: '2',
            senderName: 'Alice Smith',
            text: 'Meeting moved to 5 PM.',
            time: DateTime.now().subtract(const Duration(hours: 2)),
          ),
          Message(
            id: 'm5',
            senderId: '3',
            senderName: 'Bob Johnson',
            text: 'See you all there!',
            time: DateTime.now().subtract(const Duration(hours: 1)),
          ),
        ],
      ),
      Channel(id: '2', name: 'flutter-dev', unread: 0, messages: []),
    ];

    // Predefined users with some unread DM counts to showcase badges
    users = [
      User(
        id: '2',
        name: 'Alice Smith',
        email: 'alice@workspace.com',
        unread: 2,
      ),
      User(id: '3', name: 'Bob Johnson', email: 'bob@devteam.io', unread: 0),
      User(
        id: '4',
        name: 'Charlie Dev',
        email: 'charlie@codehub.com',
        unread: 1,
      ),
    ];

    // Seed a couple of DM threads
    dms = [
      DM(
        userId: '2',
        messages: [
          Message(
            id: 'd1',
            senderId: '2',
            senderName: 'Alice Smith',
            text: 'Did you see the PR?',
            time: DateTime.now(),
          ),
          Message(
            id: 'd2',
            senderId: '2',
            senderName: 'Alice Smith',
            text: 'Need your review.',
            time: DateTime.now(),
          ),
        ],
      ),
      DM(
        userId: '4',
        messages: [
          Message(
            id: 'd3',
            senderId: '4',
            senderName: 'Charlie Dev',
            text: 'Sent the API keys.',
            time: DateTime.now(),
          ),
        ],
      ),
    ];
  }

  /// Restores session from local storage and starts mock traffic
  Future<void> loadUser() async {
    final name = await LocalStorage.getUserSession();
    if (name != null) {
      currentUser = User(id: '1', name: name, email: '$name@workspace.com');
      _startMockTraffic();
    }
    notifyListeners();
  }

  /// Registers a user in local storage (no backend)
  Future<String?> register(String name, String email, String password) async {
    final success = await LocalStorage.registerUser(name, email, password);
    return success ? null : "Username is already taken.";
  }

  /// Validates credentials and creates a local session
  Future<String?> login(String name, String password) async {
    final isValid = await LocalStorage.validateLogin(name, password);
    if (!isValid) return "Invalid username or password.";

    currentUser = User(id: '1', name: name, email: '$name@workspace.com');
    await LocalStorage.saveUserSession(name);
    _startMockTraffic();
    notifyListeners();
    return null;
  }

  /// Clears session and resets view state
  void logout() {
    currentUser = null;
    activeChannel = null;
    activeDMUser = null;
    _mockTrafficTimer?.cancel();
    LocalStorage.logout();
    notifyListeners();
  }

  /// Switches UI to a channel and clears its unread badge
  void setChannel(Channel c) {
    activeChannel = c;
    activeDMUser = null;
    searchQuery = '';
    c.unread = 0;
    notifyListeners();
  }

  /// Opens a DM thread and clears unread for that user
  void openDM(User u) {
    activeDMUser = u;
    activeChannel = null;
    searchQuery = '';
    u.unread = 0;
    notifyListeners();
  }

  /// Sends a message to the currently active context (channel or DM)
  void sendMessage(String text) {
    if (text.trim().isEmpty || currentUser == null) return;

    final msg = Message(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      senderId: currentUser!.id,
      senderName: currentUser!.name,
      text: text,
      time: DateTime.now(),
    );

    if (activeChannel != null) {
      activeChannel!.messages.add(msg);
      _simulateReply(channelId: activeChannel!.id);
    } else if (activeDMUser != null) {
      final dm = _getOrCreateDM(activeDMUser!.id);
      dm.messages.add(msg);
      _simulateReply(userId: activeDMUser!.id);
    }

    notifyListeners();
  }

  /// Adds a delayed reply to mimic teammate interaction and update unread counters
  void _simulateReply({String? channelId, String? userId}) {
    Future.delayed(const Duration(seconds: 2), () {
      if (currentUser == null) return;

      if (channelId != null) {
        final reply = Message(
          id: 'rep_${DateTime.now().millisecondsSinceEpoch}',
          senderId: '3',
          senderName: 'Bob Johnson',
          text: 'Acknowledged! I will look into this.',
          time: DateTime.now(),
        );

        final targetChannel = channels.firstWhere((c) => c.id == channelId);
        targetChannel.messages.add(reply);

        // Only increase unread if user is not viewing this channel
        if (activeChannel?.id != channelId) targetChannel.unread++;
      } else if (userId != null) {
        final sender = users.firstWhere((u) => u.id == userId);

        final reply = Message(
          id: 'rep_${DateTime.now().millisecondsSinceEpoch}',
          senderId: sender.id,
          senderName: sender.name,
          text: 'Got it. Let me get back to you soon!',
          time: DateTime.now(),
        );

        final targetDM = _getOrCreateDM(userId);
        targetDM.messages.add(reply);

        // Only increase unread if this DM is not currently open
        if (activeDMUser?.id != userId) sender.unread++;
      }

      notifyListeners();
    });
  }

  /// Periodically injects messages into a channel to demonstrate unread updates
  void _startMockTraffic() {
    _mockTrafficTimer?.cancel();

    _mockTrafficTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (currentUser == null) return;

      final devChannel = channels[1];

      devChannel.messages.add(
        Message(
          id: 'traffic_${DateTime.now().millisecondsSinceEpoch}',
          senderId: '4',
          senderName: 'Charlie Dev',
          text: 'Just found a great tutorial for Flutter Animations!',
          time: DateTime.now(),
        ),
      );

      if (activeChannel?.id != devChannel.id) devChannel.unread++;

      notifyListeners();
    });
  }

  /// Returns an existing DM thread or creates one lazily
  DM _getOrCreateDM(String userId) {
    return dms.firstWhere(
      (d) => d.userId == userId,
      orElse: () {
        final newDM = DM(userId: userId, messages: []);
        dms.add(newDM);
        return newDM;
      },
    );
  }

  /// Returns messages for the active context and applies search filter if any
  List<Message> getMessages() {
    List<Message> msgs = [];

    if (activeChannel != null) {
      msgs = activeChannel!.messages;
    } else if (activeDMUser != null) {
      msgs = _getOrCreateDM(activeDMUser!.id).messages;
    }

    if (searchQuery.isEmpty) return msgs;

    final q = searchQuery.toLowerCase();
    return msgs.where((m) => m.text.toLowerCase().contains(q)).toList();
  }
}
