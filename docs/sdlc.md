# How code gets to main (our SDLC guardrails)

Every change goes: **branch > PR > checks > review > squash merge > (infra) approved apply**.
Each step has a guardrail. A plain-language guide with exercises lives in
the Claude explainer; this page is the reference.

| Control | Where it lives | What it stops | See it working |
|---|---|---|---|
| Ruleset `protect-main` | `.github/rulesets/main.json`, applied by `scripts/github-settings.sh` | Direct pushes, force pushes, deleting `main`, merging red PRs | `git push origin main` is refused |
| Required checks | Same ruleset | Merging code that fails build, tests, secret scan or CodeQL | Merge button stays grey until green |
| PR template | `.github/pull_request_template.md` | Forgetting security basics | New PR opens with the checklist |
| CODEOWNERS | `.github/CODEOWNERS` | Sensitive files changing without the owner | PR sidebar shows the owner as reviewer |
| Gitleaks | `.github/workflows/security.yml` | Secrets committed to git | Fake key in a PR turns it red |
| Secret push protection | GitHub setting (public repos) | Known secret formats reaching GitHub at all | `git push` with a token is blocked |
| CodeQL (actions) | `.github/workflows/codeql.yml` | Unsafe workflows (script injection, broad permissions) | Security > Code scanning |
| Dependabot | `.github/dependabot.yml` + alerts | Known-vulnerable packages | Weekly PRs, Security > Dependabot |
| Checkov | `.github/workflows/infra.yml` | Insecure Terraform (open storage, no TLS) | Infra checks log |
| `dev` environment | GitHub setting + `infra.yml` | PR plans using a powerful identity | Plan job shows "dev", Azure role is Reader |
| `prod` environment | GitHub setting + `infra.yml` | Changing Azure without approval, or from any branch but `main` | Apply job waits for "Review deployments" |
| Signed commits | `docs/commit-signing.md` | Someone faking commits as you | Green Verified badge |
| Definition of Done | `docs/definition-of-done.md` | "Done" meaning different things | PR template links to it |
| SECURITY.md | repo root | Vulnerabilities reported in public | Security > Report a vulnerability |

## The Dart gap

CodeQL cannot read Dart, so no tool here does deep data-flow analysis
(for example "user input reaches a SQL string") on the Flutter code. We cover
it with:

- `flutter analyze` with strict lints (fails the build).
- Dependabot alerts on `pubspec.lock` packages.
- Drift's typed queries, which make SQL injection hard by design.
- Human review with the PR security checklist.
- Later options: Semgrep (Dart support is beta), and MobSF to scan the built
  APK (Sprint 6, before release).

## Two identities, two environments

| | dev | prod |
|---|---|---|
| Used by | `Plan (dev)` on PRs | `Apply (prod)` on merge to main |
| Azure app | `twoinone-github-plan` | `twoinone-github-apply` |
| Azure rights | Reader on rg-twoinone, read and lock state | Contributor on rg-twoinone, write state |
| Approval | none | Orem must approve |
| Branches allowed | any PR from this repo (not forks) | `main` only |

The Azure side trusts a token only if its subject is
`repo:byt3kn8@62249915/twoinone@1476057185:environment:prod` (owner and repo ids, so a renamed or re-created repo can't match). GitHub only issues that token to a
job that passed the prod approval. So a PR, even a malicious one, can at
most read.

A separate dev **Azure** stack (its own database and so on) would double the
monthly cost, so for v0.1 "dev" means plan-only against the one stack.
Revisit in Phase 2.

## Applying the settings

GitHub settings are not files, so `scripts/github-settings.sh` applies them
with the `gh` CLI. The ruleset, prod approvals, CodeQL and secret scanning
are free on **public** repos. On a private repo they need paid plans, and
the script says which step was skipped.
