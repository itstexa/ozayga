# Ozayga

Mobile-first shared worlds for friends and partners. Chat, play, care for a pet, and build a daily streak together.

## v0.1 — local interactive prototype
- Turkish mobile UI with chat, games, pet and daily missions.
- Two simulated local identities; switch the sender in chat.
- Pass-and-play tic-tac-toe and a Turkish word puzzle.
- Shared XP, coins, pet feeding and daily streak rules.
- No account, network chat, real multiplayer or persistence yet. All demo data resets on restart.

## Run
Install Flutter 3.50.2 (CI version, Dart >=3.14), then from the repository root:

```sh
flutter create --platforms=android,ios,web --org com.itstexa --project-name ozayga .
flutter pub get
flutter analyze
flutter test
flutter run -d chrome
```

Use an Android emulator or an iOS simulator on macOS for native development. Platform runners are generated in this phase and not committed yet; inspect the generated identifiers before shipping. Do not use --overwrite. No service credentials are needed for the demo.

See [product roadmap](docs/roadmap.md) and [architecture](docs/architecture.md). No third-party application code or art is vendored. No open-source license has been selected for Ozayga.
