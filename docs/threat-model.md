# Twoinone v0.1 threat model (STRIDE)

One page. Written in Sprint 1 (Dec 2026); review it before release in Sprint 6.

## What we protect

- **Farm records**: flocks, daily entries, health events, money in and out.
  Low sensitivity on their own, but they show the family's income.
- **Personal data**: names and emails of 3 users (Orem and parents), farm
  county and ward. Covered by the Kenya Data Protection Act 2019.
- **Access**: Azure subscription, GitHub repo, Entra sign-in.

## Where data flows

Phone (encrypted Drift DB) -> HTTPS -> Sync API (Container Apps, Sprint 4)
-> PostgreSQL (South Africa North). GitHub Actions deploys with OIDC.

Trust boundaries: the phone, the internet, Azure, GitHub.

## Threats and controls

| STRIDE | Threat | Control | Status |
|---|---|---|---|
| **S**poofing | Someone signs in as Mama | Entra External ID email codes, OIDC + PKCE, refresh token in Android Keystore | Sprint 4 |
| **S**poofing | Fake pipeline deploys to Azure | OIDC federated credentials bound to this repo's `dev` and `prod` environments; no stored secrets | Sprint 1 ✅ |
| **S**poofing | Someone pushes commits as Orem | Signed commits; ruleset can require them on `main` | Guide ✅, enforce when keys set up |
| **T**ampering | Records edited on a stolen phone | SQLCipher database, 256-bit random key in Keystore; optional PIN | Key ✅ Sprint 1, PIN later |
| **T**ampering | A retried push duplicates or overwrites records | Idempotent `change_id`, append-only entries, server-ordered `server_version`, losers kept in `sync_conflicts` | Schema ✅, API Sprint 4 |
| **T**ampering | Infra changed outside code | Terraform only via pipeline; apply needs approval in `prod`, from `main` only; state in Entra-only storage with versioning | Sprint 1 ✅ |
| **T**ampering | Unreviewed or failing code reaches `main` | Ruleset: PR required, required checks, no force push or delete, squash only | Guardrails PR |
| **R**epudiation | "I did not log that" | `updated_by` and `device_id` on every row; server logs in App Insights | Schema ✅ |
| **I**nformation disclosure | Lost phone exposes data | Encrypted DB; Android backup off (`allowBackup=false`) | Sprint 1 ✅ |
| **I**nformation disclosure | Database reachable from internet | Entra-only auth (no passwords), TLS 1.2+, no firewall rules yet; RLS by `farm_id` in Sprint 4 | Sprint 1 ✅ partial |
| **I**nformation disclosure | Secrets leak in git | Gitleaks on every push and weekly; no secrets needed (OIDC, managed identity) | Sprint 1 ✅ |
| **I**nformation disclosure | Personal data in logs | No names, emails or phone numbers in logs; location is county/ward only, never GPS | Rule set; check in Sprint 6 |
| **D**enial of service | Cost blow-up or log flood | Budget alert (~KES 3,000/month), Log Analytics 0.5 GB/day cap | Sprint 1 ✅ |
| **D**enial of service | No signal at the farm | Offline-first: phone works with no network | By design |
| **E**levation of privilege | Pipeline does more than deploy | Contributor on one resource group only; cannot assign roles | Sprint 1 ✅ |
| **E**levation of privilege | A PR gets the deploy identity | PR plans use a separate Reader identity (`dev`); Contributor identity only trusts `prod` | Guardrails PR |
| **E**levation of privilege | Workflow injection | CodeQL for Actions; minimal `permissions:`; no fork PRs get Azure tokens | Guardrails PR |
| **E**levation of privilege | Worker sees another farm's data (Phase 2) | `farm_members` roles checked by API + Postgres RLS as a second wall | Sprint 4 |
| **E**levation of privilege | Vulnerable dependency | Dependabot weekly; Trivy on API image (Sprint 4); OWASP ZAP baseline (Sprint 6) | Dependabot ✅ |

## Accepted risks for v0.1 (revisit in Phase 2)

- Postgres and Key Vault have no private endpoints (a VNet adds cost).
  Mitigated by Entra-only auth, no firewall rules, and Key Vault public access off.
- No geo-redundant backups. 7-day point-in-time restore only.
- No certificate pinning yet.
- CodeQL cannot scan Dart. Covered by lints, Dependabot and review (docs/sdlc.md).
- The plan identity can write the Terraform state container (needed to lock
  state and create it on first run). Someone who can push a branch to this
  repo could tamper with state, and the next apply could act on it. Only
  Orem can push; forks never get Azure tokens; blob versioning keeps 14 days
  of history. Revisit if more people get write access.
- With one developer, PRs need 0 approvals. Add a reviewer requirement when a second person joins.
- Hosting in South Africa is a cross-border transfer. **Check with a Kenyan
  data protection lawyer before Phase 2**, together with ODPC registration.

## If something goes wrong

Breach of personal data: notify the ODPC within 72 hours of becoming aware.
Steps go in the runbook (Sprint 6).
