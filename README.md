# carpets_tasks

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Android release APK

The GitHub Actions workflow builds a release APK on pushes to `main`, pull
requests targeting `main`, and manual runs. To start a manual build, open the
**Actions** tab and run **Build Android Release APK**.

After a successful run, download `carpets-tasks-release-apk` from the run's
**Artifacts** section. The artifact is retained for 14 days.

The current Android release build uses the debug signing key configured in
`android/app/build.gradle.kts`. Configure a private release key before
distributing builds through Google Play or other production channels.
