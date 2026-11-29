# Twoinone

Farm and market, two in one. An offline-first, Android-first farm app for
Kenyan poultry farmers, starting with a 500-bird pilot.

## What is here

| Folder | What |
|---|---|
| `app/` | Flutter app. Encrypted Drift (SQLCipher) database on the phone. |
| `infra/` | Terraform for Azure (South Africa North). |
| `api/` | Sync API (from Sprint 4). |
| `docs/` | Threat model, and later the runbook. |

## Run the app locally

You need Flutter 3.50 and Android Studio (for the emulator and Android SDK).
Full setup, including the NDK version: [docs/dev-setup.md](docs/dev-setup.md).

```bash
cd app
flutter pub get
flutter test              # 8 tests: encryption, schema, home screen
flutter run               # with an emulator or phone plugged in
```

If you change `app/lib/data/tables.dart`, regenerate the database code:

```bash
dart run build_runner build --delete-conflicting-outputs
```

## Infrastructure

1. Run `scripts/github-settings.sh` on your laptop (creates the `dev` and `prod` environments, the ruleset and security settings).
2. Run `infra/bootstrap/bootstrap.sh` once in Azure Cloud Shell.
3. Run the `gh variable set` lines it prints, on your laptop.

After that, a PR that touches `infra/` shows a Terraform plan (read-only
`dev` identity), and a merge to `main` applies it after you approve the
`prod` deployment.

Check locally without Azure:

```bash
cd infra
terraform init -backend=false
terraform validate
```

## How changes reach main

Branch, PR, green checks, squash merge. Direct pushes to `main` are blocked.
See [docs/sdlc.md](docs/sdlc.md) for every guardrail, and
[docs/definition-of-done.md](docs/definition-of-done.md).
Found a security problem? See [SECURITY.md](SECURITY.md).

## CI (required checks)

- **App checks**: analyze, test, build an APK (download it from the run's Artifacts).
- **Infra checks**: fmt, validate, Checkov. Then plan on PR (`dev`), apply on merge (`prod`, needs approval).
- **Gitleaks**: secret scan on every push and weekly. Dependabot weekly.
- **CodeQL (actions)**: scans the workflows themselves. CodeQL has no Dart support (see docs/sdlc.md).
