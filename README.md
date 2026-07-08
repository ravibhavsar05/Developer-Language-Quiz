# 🚀 Developer Language Quiz

A premium, interactive, and beautifully designed Flutter quiz application for developers to test and improve their knowledge across multiple programming languages and web technologies.

---

## 📱 App Demo

Watch the application in action:

![Developer Language Quiz Demo](app_demo.webp)

### 📦 Android Demo APK
You can install and test the application on your Android device by downloading the pre-built APK:
- **Download Release APK:** [app-release.apk](app-release.apk)

---

## 🌟 Features

- **Multi-Language Quizzes:** Challenge yourself with diverse questions covering all supported languages: **Python, JavaScript, Java, C++, HTML, CSS, SQL, and Dart**.
- **Result & Progress Visualization:** Visualize your quiz results and progress using interactive, custom-animated **Pie Charts** and **Bar Charts** for detailed performance breakdown.
- **Check Given Answers:** Easily review your completed quiz attempts to check your given answers against the correct answers and see the time taken for each question.
- **Interactive UI:** Smooth transitions, rich micro-animations, and modern styling matching premium iOS/Android design languages.
- **Dynamic Quiz Flow:** Tracks time, score, and progress in real-time.
- **Adaptive Dark Mode Support:** Clean, easy-on-the-eyes typography and custom themes.

---

## 🛠️ Tech Stack & Architecture

- **Framework:** [Flutter](https://flutter.dev) (iOS and Android support)
- **State Management:** [GetX](https://pub.dev/packages/get) for fast, reactive programming
- **Design & Typography:** [Google Fonts (Poppins)](https://pub.dev/packages/google_fonts)
- **Data Layer:** Local JSON assets defining comprehensive question databases

### Project Structure

```text
lib/
├── controllers/
│   └── quiz_controller.dart  # Handles quiz state, scoring, timers, and reviews
├── models/
│   └── (Contains data models for quiz structures)
├── screens/
│   ├── home_screen.dart      # Language selection hub
│   ├── quiz_screen.dart      # Interactive timed questions
│   ├── result_screen.dart    # Performance reports
│   └── review_screen.dart    # Question-by-question post-mortem
└── main.dart                 # Application entrypoint & GetX initialization
```

---

## 🚀 Getting Started

### Prerequisites

- Flutter SDK (v3.0.0 or higher recommended)
- Android Studio / VS Code with Flutter extension
- Xcode (for iOS deployment, macOS only)

### Installation

1. **Clone the repository:**
   ```bash
   git clone <repository-url>
   cd developer_language_quiz
   ```

2. **Install dependencies:**
   ```bash
   flutter pub get
   ```

3. **Run the app:**
   - On a connected emulator/device:
     ```bash
     flutter run
     ```
