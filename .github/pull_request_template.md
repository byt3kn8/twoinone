## What and why

<!-- One or two sentences. Link the issue or plan item. -->

## How I tested it

<!-- Commands you ran, what you saw. Screenshots for UI changes. -->

## Security checklist

Tick each box, or write "n/a" and why. See docs/definition-of-done.md.

- [ ] No secrets, keys, tokens or real farm data in the code, tests or screenshots
- [ ] No names, emails, phone numbers or GPS in logs (county/ward only)
- [ ] New or changed data is stored in the encrypted database, never plain files or shared prefs
- [ ] Input from users or the network is validated
- [ ] New dependency? It is maintained, widely used, and pinned in the lock file
- [ ] Workflow change? Permissions stay minimal, no `${{ }}` of untrusted input inside `run:`
- [ ] Infra change? Least privilege kept, and the Terraform plan was read
- [ ] Threat model (docs/threat-model.md) updated if a trust boundary or data flow changed

## Definition of Done

- [ ] All required checks are green
- [ ] Tests added or updated for the change
- [ ] Docs or README updated if behaviour or setup changed
