# Developer setup

## Windows laptop (works as of Nov 2026)

1. Flutter 3.50.1 (stable) and Android Studio.
2. In Android Studio: **Settings > Languages & Frameworks > Android SDK >
   SDK Tools**, tick **Show Package Details**, and install
   **NDK (Side by side) 28.2.13676358**. The build needs this exact version
   and did not download it by itself. Without it, `flutter build apk`
   fails with an NDK error.
3. `flutter doctor` should show no errors for Android.
4. Git Bash (comes with Git for Windows) for the scripts in this repo.
5. GitHub CLI: `winget install GitHub.cli`, then `gh auth login`.
6. Sign your commits: see [commit-signing.md](commit-signing.md).

## Check it works

```bash
cd app
flutter pub get
flutter test
flutter build apk --debug
```
