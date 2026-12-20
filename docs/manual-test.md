# Test day: airplane-mode script (Sprint 2, #19)

Proves the Sprint 2 goal on a real phone: **farm records work with no
network and survive a restart.** About 30 minutes.

The automated half is `app/test/test_day_test.dart`. It runs the same path
on an encrypted database file in CI. This script checks the screens and
the real phone.

Use made-up test data only. No real farm records until the GATE is cleared
(vet sign-off, lawyer on Kenya DPA, encryption confirmed).

## What you need

- A cheap Android phone (Android 8 or newer), with a USB cable and USB
  debugging on (Settings > About phone > tap Build number 7 times, then
  Developer options > USB debugging).
- The CI APK from `main`: GitHub > Actions > **App** > latest run on `main`
  > Artifacts > `twoinone-apk-<sha>`. Unzip it to get `app-release.apk`.
- On Windows, adb is at
  `$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe`.

## Install

```powershell
$adb = "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe"
& $adb devices                                   # phone listed as "device"
& $adb uninstall ke.twoinone.twoinone            # OK if it says "not installed"
& $adb install .\app-release.apk
```

Uninstall first: the CI APK is signed with a different key from your
laptop builds, and the database schema is still v1 (no upgrades yet).

Write down: phone model, Android version, APK `<sha>`.

## The script

Turn **airplane mode ON** and **Wi-Fi OFF** before step 1. Keep them off
until step 10. Dates: "today" is the day you test.

| # | Do this | Expect |
|---|---------|--------|
| 1 | Open Twoinone. Tick both boxes. Tap **Continue**. | Draft banner shows. Then "Set up your farm". |
| 2 | Farm name `Test Farm`, your name `Orem`, any county. **Add a worker**: `Test Worker`, job Worker. Tap **Save farm**. | "Add your first batch". |
| 3 | Name `Batch 1`, chicks arrived **2 days ago**, chicks in `500`, leave alert at 3. Tap **Save batch**. | Owner app (Today, Dashboard, Rounds, Money all "Coming soon"). |
| 4 | Tap the switch-person icon (top right). Pick **Test Worker (Worker)**. | Home: Batch 1, **Day 3 of 42**, birds alive **500**, both rounds "Not done yet". |
| 5 | **Morning round**: Yes I'm well, footbath, count **2 dead, 1 sick**, feed **1 bag**, tick a few, **Save round**. | "Round saved. Asante!". Home: birds alive **498**, deaths today 2 (alert at 3), morning "Done today". |
| 6 | **Evening** tab: dead since morning **1**. | "3 deaths today" and the red **Call the vet** box (alert level 3 reached). |
|   | Tick some jobs. **Save evening round**. | "Lala salama". |
| 7 | **Flock** tab > **Weigh birds** (ticket #28). First enter `0` in Average weight and tap **Save weigh-in**. | An error shows. Nothing is saved. |
|   | Keep **10 birds**, enter `180` in Average weight, tap **Save weigh-in**. | "Weigh-in saved. Asante!". The Avg weight row shows **180 g** and today's date. If #28 is not merged yet, write "skipped, #28". |
| 8 | **Restart**: swipe the app away, then Settings > Apps > Twoinone > **Force stop**. Open it again. Switch to Test Worker. | No consent or farm setup again. Day 3, birds alive **497**, both rounds "Done today". |
| 9 | **Reboot the phone** (airplane mode still on). Open Twoinone. Switch to Test Worker. | Same as step 8. This proves the database key in the Android Keystore survives a reboot. |
| 10 | **Flock** tab. Then turn airplane mode off and reopen the app. | Chicks in 500, deaths so far **3**, mortality **0.6%**, day of age 3, vaccine plan says "Not vet-signed". Nothing changes with signal back (sync comes in Sprint 4). |

**Birds alive check:** 500 chicks - 2 dead (morning) - 1 dead (evening) =
**497**. Sick birds are still alive.

The switch-person menu is in the CI APK only because CI builds it with
`--dart-define=PERSON_SWITCH=true`. A farmer's build will not have it, and
sign-in replaces it in Sprint 4.

## Encryption check (open GAP item)

Run from the repo root, phone plugged in:

```powershell
.\scripts\check-db-encrypted.ps1
```

- **Part A (real phone, CI APK):** must print `PASS A`. Android refuses
  to hand the app's private files to a USB cable ("not debuggable").
- **Part B (emulator, debug build):** run `flutter clean`, then
  `flutter run`, finish farm setup, and run the script again with
  `-Serial emulator-5554`. It copies `twoinone.db` off and must print
  `PASS B`: the file does not start with `SQLite format 3`, so it can't
  be opened without the key.

What this does **not** cover: a rooted phone with the app open (the key is
in memory then), or someone who knows the phone's screen lock. Both are in
`docs/threat-model.md`.

## Results

| # | Pass / Fail | Notes |
|---|-------------|-------|
| 1 | | |
| 2 | | |
| 3 | | |
| 4 | | |
| 5 | | |
| 6 | | |
| 7 | | |
| 8 | | |
| 9 | | |
| 10 | | |
| Enc A | | |
| Enc B | | |

Phone: ______ Android: ______ APK sha: ______ Date: ______

A fail: take a screenshot (test data only), note the step, and open an
issue with the `bug` label.

## End-of-sprint note

Fill in after the run, then commit it here.

- **What worked:**
- **What broke or felt slow:**
- **What my parents would trip on:**
- **Change for Sprint 3:**
