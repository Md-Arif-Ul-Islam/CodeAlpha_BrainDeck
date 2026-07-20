# 🧠 BrainDeck

> **BrainDeck** is a modern, cross-platform flashcard quiz app designed for active recall and spaced repetition learning. Built with **Flutter**, **Provider**, and **SQLite**, it provides an intuitive offline-first experience with deck management, study analytics, and customizable themes across mobile, desktop, and web.

---

## ✨ Features

- 🎯 **Interactive Study Mode**: Flip flashcards to test your recall, mark answers as *Got It* or *Needs Review*, and view real-time progress.
- 🗂️ **Deck & Category Management**: Seamlessly add, edit, filter, and organize flashcards by categories and difficulty levels (*Easy*, *Medium*, *Hard*).
- 📊 **Study Analytics & Progress Tracking**: Automatically tracks view counts, completion rates, last studied timestamps, and study session history.
- 🌓 **Material 3 Design & Dark Mode**: Dynamic light and dark themes with smooth transitions and Material 3 design system.
- 💾 **Offline-First Storage**: Powered by SQLite (`sqflite` for mobile, `sqflite_common_ffi` for desktop) for reliable local data persistence.
- 🚀 **Cross-Platform Ready**: Single codebase targeting Android, iOS, Windows, macOS, Linux, and Web.
- 🎁 **Preset Sample Cards**: Pre-loaded starter decks so you can start studying immediately after installation.

---

## 🛠️ Tech Stack & Architecture

| Layer | Technology / Package | Description |
| :--- | :--- | :--- |
| **Framework** | [Flutter](https://flutter.dev) (Dart SDK `>=3.0.0`) | Cross-platform UI toolkit |
| **State Management** | [`provider`](https://pub.dev/packages/provider) | Reactive state management & dependency injection |
| **Database** | [`sqflite`](https://pub.dev/packages/sqflite) / [`sqflite_common_ffi`](https://pub.dev/packages/sqflite_common_ffi) | Local SQLite persistence across mobile & desktop |
| **Asset Generation** | [`flutter_launcher_icons`](https://pub.dev/packages/flutter_launcher_icons) | Multi-platform app icon generation |
| **Formatting & Utilities** | [`intl`](https://pub.dev/packages/intl), [`path_provider`](https://pub.dev/packages/path_provider) | Date/time formatting and platform directory resolving |

### 📂 Project Structure

```text
lib/
├── database/
│   └── sqlite_helper.dart      # SQLite database initialization & CRUD queries
├── models/
│   ├── category.dart           # Category data model
│   ├── flashcard.dart          # Flashcard & card statistics model
│   └── study_session.dart      # Study session summary model
├── providers/
│   └── flashcard_provider.dart # ChangeNotifier provider for app state & DB sync
├── screens/
│   ├── add_flashcard/          # New flashcard creation screen
│   ├── edit_flashcard/         # Edit existing flashcard screen
│   ├── flashcard_list/         # Flashcard browsing, searching, and filtering
│   ├── settings/               # App settings & theme toggling
│   ├── study/                  # Study dashboard & interactive card study session
│   ├── main_navigation_holder.dart # Bottom navigation bar wrapper
│   └── splash_screen.dart      # Animated startup splash screen
├── utils/
│   ├── constants.dart          # App-wide constants & defaults
│   └── theme.dart              # Material 3 Light & Dark themes
└── main.dart                   # Application entry point & desktop FFI initialization
```

---

## 🚀 Getting Started

### Prerequisites

Ensure you have the following installed on your development machine:

- **[Flutter SDK](https://docs.flutter.dev/get-started/install)** (v3.0.0 or higher)
- **[Dart SDK](https://dart.dev/get-dart)** (v3.0.0 or higher)
- IDE (VS Code, Android Studio, or IntelliJ IDEA) with Flutter extensions

### Installation

1. **Clone the repository:**
   ```bash
   git clone https://github.com/Md-Arif-Ul-Islam/CodeAlpha_BrainDeck.git
   cd BrainDeck
   ```

2. **Install dependencies:**
   ```bash
   flutter pub get
   ```

3. **Run the application:**
   - **Desktop (Windows/macOS/Linux):**
     ```bash
     flutter run -d windows
     ```
   - **Mobile (Android/iOS):**
     ```bash
     flutter run -d android
     ```
   - **Web:**
     ```bash
     flutter run -d chrome
     ```

---

## 💾 Database Schema

BrainDeck uses SQLite with four interconnected tables:

- **`categories`**: Stores card categories (`id`, `name`).
- **`flashcards`**: Stores cards (`id`, `question`, `answer`, `category_id`, `difficulty`, `created_at`).
- **`card_stats`**: Tracks card performance (`card_id`, `times_viewed`, `times_completed`, `last_studied_at`).
- **`study_sessions`**: Logs overall study sessions (`id`, `start_time`, `end_time`, `cards_viewed`, `cards_completed`).

---

## 🎨 Asset & App Icon Generation

To regenerate launcher icons for all target platforms:

```bash
dart run flutter_launcher_icons
```

---

© 2026 Md-Arif-Ul-Islam. All rights reserved