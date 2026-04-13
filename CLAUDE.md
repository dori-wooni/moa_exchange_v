# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Commands

```bash
# Install dependencies
flutter pub get

# Run the app
flutter run

# Run tests
flutter test

# Run a single test file
flutter test test/widget_test.dart

# Analyze/lint
flutter analyze

# Build for specific platforms
flutter build apk        # Android
flutter build ios        # iOS
flutter build web        # Web
flutter build windows    # Windows
```

## Architecture

This is a Flutter multi-platform app (Android, iOS, macOS, Linux, Windows, Web) using Dart SDK >=3.11.4.

Currently early-stage — `lib/main.dart` contains the default Flutter counter scaffold. The app uses Material Design 3 with a deep purple color scheme.

**Linting:** Configured via `analysis_options.yaml`, extending `package:flutter_lints/flutter.yaml`.
