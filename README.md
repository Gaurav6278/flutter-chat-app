# 💬 Flutter Slack-like Chat App

A modern Slack-inspired chat application built using Flutter. This project simulates a real-time messaging environment with channels and direct messages using local data storage and Provider-based state management.

---

## 🚀 Features

### 🔐 Authentication (Simulated)

- Login & Signup using local storage (`SharedPreferences`)
- Input validation (username, email, password)
- Error handling and user feedback
- Persistent session (auto-login)

---

### 💬 Messaging System

- Channel-based messaging (e.g., #general, #flutter-dev)
- Direct Messages (1-to-1 chat)
- Message bubbles with sender distinction
- Timestamp display for each message

---

### 📂 Workspace Features

- Channel list with active highlighting
- Direct message user list
- Unread message badges (channels & DMs)
- Automatic unread reset when opened

---

### ⚡ Simulated Real-time Behavior

- Auto-replies to mimic teammate interaction
- Background message injection using timers
- Dynamic unread count updates

---

### 🔍 Message Search

- Search messages within current chat
- Real-time filtering using keyword match

---

## 🛠️ Tech Stack

- **Flutter (Dart)**
- **Provider** (State Management)
- **SharedPreferences** (Local Storage)

---

## 🧠 State Management (Provider)

`AppState` acts as the central state manager:

- Current logged-in user
- Channels and their messages
- Direct message threads
- Active channel / DM selection
- Unread message tracking
- Search filtering
- Simulated real-time updates

UI interacts using:

- `context.watch()` → rebuild UI
- `context.read()` → trigger actions

---

## 📦 Project Setup

```bash
git clone https://github.com/Gaurav6278/flutter-chat-app.git
cd flutter-chat-app
flutter pub get
flutter run
```

---

## 📁 Folder Structure

```
lib/
│
├── models/        # Data models (User, Channel, Message, DM)
├── providers/     # AppState (global state management)
├── screens/       # UI screens (Login, Signup, Home, Chat, DM)
├── widgets/       # Reusable UI components
├── services/      # Local storage logic
```

---

## 🎨 UI/UX Highlights

- Modern glassmorphism-inspired UI
- Responsive layout (mobile + desktop friendly)
- Smooth user feedback (loading indicators, snackbars)
- Clean and minimal design

---

## 🧪 How to Test

- Sign up with a new user
- Log in using credentials
- Switch between channels and DMs
- Send messages
- Observe auto-replies and unread badges
- Try search functionality

---

## 👨‍💻 Author

**Gaurav Thakur**
B.Tech CSE (AI & ML)
Flutter & AI Enthusiast

---

## 📌 Notes

- This is a frontend-only prototype (no backend)
- Data is stored locally for simulation purposes
- Designed to demonstrate UI/UX and state management concepts

---
