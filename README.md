# 🌟 Flutter Portfolio App

A **personal portfolio application** built using **Flutter & Dart**. This app highlights my skills, projects, and experience with a sleek design and smooth animations. It is cross-platform and can run on **Android, Web, and Windows**.

---

## ✨ Features

* 🎨 Modern, responsive UI with animations
* 🏠 Home screen with personal intro
* 💼 Project showcase with details
* 📱 Cross-platform support (Mobile, Web, Desktop)
* ⚡ Optimized and lightweight

---

## 🛠 Tech Stack

* **Framework:** Flutter
* **Language:** Dart
* **Platforms:** Android, Web, Windows

---

## 📂 Folder Structure

```
.
├── android/        # Native Android code
├── assets/         # Images, fonts, icons
├── build/          # Build outputs (ignored)
├── lib/            # Main Dart source code
├── test/           # Unit tests
├── web/            # Web build outputs (ignored)
├── windows/        # Windows build files
└── pubspec.yaml    # Dependencies
```

---

## 🚀 Getting Started

### Prerequisites

* Install [Flutter SDK](https://docs.flutter.dev/get-started/install)
* Verify setup with:

  ```bash
  flutter doctor
  ```

### Run the App

```bash
# Get dependencies
flutter pub get

# Run on connected device or emulator
flutter run
```

---

## 🔮 Future Enhancements

* Detailed project descriptions
* Contact section with form integration
* Dark/Light theme toggle

---

## 🙌 Credits

Built with ❤️ using **Flutter & Dart**.


## 🌐 Web deployment

The portfolio is a Flutter Web application. Netlify is configured through `netlify.toml` to:

- Install or reuse the stable Flutter SDK.
- Run `flutter pub get`.
- Build the production site with `flutter build web --release`.
- Publish the generated `build/web` directory.

Connect this GitHub repository to a Netlify site and set the production branch to `main`. Netlify will then build and deploy each new push automatically.

## ✅ Continuous integration

GitHub Actions runs on pushes and pull requests targeting `main`. The workflow installs Flutter, runs `flutter analyze`, executes the test suite, builds the production web bundle, and uploads the build as an artifact.

Run the same checks locally:

```bash
flutter pub get
flutter analyze
flutter test
flutter build web --release
```
