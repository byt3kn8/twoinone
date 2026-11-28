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

1. Run `infra/bootstrap/bootstrap.sh` once in Azure Cloud Shell.
2. Add the variables it prints to GitHub (Settings > Secrets and variables > Actions > Variables).
3. Create a GitHub environment called `production` with yourself as a required reviewer.

After that, a PR that touches `infra/` shows a Terraform plan, and a merge to
`main` applies it after you approve.

Check locally without Azure:

```bash
cd infra
terraform init -backend=false
terraform validate
```

## CI

- **App**: analyze, test, build an APK (download it from the run's Artifacts).
- **Infra**: fmt, validate, Checkov; plan on PR, apply on merge with approval.
- **Security**: Gitleaks secret scan on every push; Dependabot weekly.
