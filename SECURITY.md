# Security policy

Twoinone is an offline-first farm app for Kenyan poultry farmers. It holds
personal data covered by the Kenya Data Protection Act 2019, so we take
reports seriously.

## Reporting a vulnerability

Please **do not** open a public issue.

- Use GitHub's private reporting: the **Security** tab > **Report a vulnerability**.
- Include what you found, how to reproduce it, and what an attacker could do.

You will get a reply within 7 days. This is a one-person project, so please
allow up to 90 days for a fix before you share details publicly. We will
credit you unless you ask us not to.

## Scope

In scope: this repository (Flutter app, Terraform, CI workflows) and, once
live, the Twoinone sync API.

Out of scope: denial of service, social engineering, and findings in
third-party services (Azure, GitHub, Google Play) that we do not control.

## Supported versions

Only the latest release and the `main` branch get fixes.

## If personal data is exposed

We notify the Office of the Data Protection Commissioner (ODPC) within 72
hours of becoming aware of a breach, and tell affected users. The steps live
in the runbook (docs/runbook.md, from Sprint 6).
