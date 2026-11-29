# Definition of Done

A change is "done" only when every line below is true. The PR template
repeats the short version, and CI enforces what it can.

## Every change

1. Merged to `main` through a PR (the ruleset blocks direct pushes).
2. Required checks green: **App checks**, **Infra checks**, **Gitleaks**, **CodeQL (actions)**.
3. Tests added or updated. `flutter test` passes locally before you push.
4. No secrets, real farm data or personal data in code, tests, logs or screenshots.
5. The security checklist in the PR is ticked, or each box says "n/a" and why.
6. README or docs updated if setup or behaviour changed.

## App changes

7. Data is stored only in the encrypted Drift database.
8. Works with no network (airplane mode test on a phone or emulator).
9. Generated Drift code is committed (CI checks this).
10. Farmer-facing words are short and plain. Swahili terms used where they help.

## Infra changes

11. Terraform plan read before merge (it shows on the PR once Azure is set up).
12. Checkov passes, or a skip has a comment saying why.
13. No new roles wider than one resource group. No secrets in state you did not expect.
14. Apply approved in the **prod** environment, and the run checked afterwards.

## Before a release (Sprint 6)

15. Threat model reviewed and updated.
16. Dependabot and code scanning alerts triaged: fixed, or accepted with a reason.
17. Vet has signed off any change to dose or care reminder schedules.
