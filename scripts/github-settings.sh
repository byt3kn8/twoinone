#!/usr/bin/env bash
# GitHub settings that cannot live in a normal file: merge rules, security
# features, the dev and prod environments, and the "protect-main" ruleset.
# Run it from the repo folder on your laptop (Git Bash or WSL on Windows),
# after `gh auth login`.
# Safe to re-run: every step creates or updates.
#
#   ./scripts/github-settings.sh                      # everything
#   ./scripts/github-settings.sh --require-signatures # also require signed commits on main
#
# See docs/sdlc.md for what each setting does and how to test it.

set -euo pipefail

REPO="${REPO:-byt3kn8/twoinone}"
REVIEWER="${REVIEWER:-byt3kn8}"     # who approves prod deployments
RULESET_FILE=".github/rulesets/main.json"
REQUIRE_SIGNATURES=false
[ "${1:-}" = "--require-signatures" ] && REQUIRE_SIGNATURES=true

warn() { echo "  ! $*" >&2; }

echo "1. Merge settings: squash only, delete branches after merge"
gh repo edit "$REPO" --enable-squash-merge --enable-merge-commit=false \
  --enable-rebase-merge=false --delete-branch-on-merge

echo "2. Security features"
gh api -X PUT "repos/$REPO/vulnerability-alerts" >/dev/null \
  && echo "  Dependabot alerts on" || warn "Dependabot alerts failed"
gh api -X PUT "repos/$REPO/automated-security-fixes" >/dev/null \
  && echo "  Dependabot security updates on" || warn "Dependabot security updates failed"
gh api -X PATCH "repos/$REPO" --input - >/dev/null <<'JSON' \
  && echo "  Secret scanning + push protection on" \
  || warn "Secret scanning needs a public repo (or paid GitHub Secret Protection)"
{"security_and_analysis": {
  "secret_scanning": {"status": "enabled"},
  "secret_scanning_push_protection": {"status": "enabled"}}}
JSON
gh api -X PUT "repos/$REPO/private-vulnerability-reporting" >/dev/null 2>&1 \
  && echo "  Private vulnerability reporting on" \
  || warn "Private vulnerability reporting needs a public repo"

echo "3. Environments"
# dev: used by PR plans. No approval, read-only Azure identity.
gh api -X PUT "repos/$REPO/environments/dev" >/dev/null && echo "  dev ready"

# prod: used by applies. Needs your approval, and only main may deploy.
REVIEWER_ID="$(gh api "users/$REVIEWER" --jq .id)"
gh api -X PUT "repos/$REPO/environments/prod" --input - >/dev/null <<JSON \
  && echo "  prod ready (reviewer: $REVIEWER, branch: main)" \
  || warn "prod approval gate needs a public repo (or GitHub Enterprise)"
{
  "wait_timer": 0,
  "prevent_self_review": false,
  "reviewers": [{"type": "User", "id": $REVIEWER_ID}],
  "deployment_branch_policy": {"protected_branches": false, "custom_branch_policies": true}
}
JSON
if ! gh api "repos/$REPO/environments/prod/deployment-branch-policies" \
     --jq '.branch_policies[].name' 2>/dev/null | grep -qx main; then
  gh api -X POST "repos/$REPO/environments/prod/deployment-branch-policies" \
    -f name=main -f type=branch >/dev/null || warn "could not limit prod to main"
fi

echo "4. Ruleset protect-main"
BODY="$(cat "$RULESET_FILE")"
if $REQUIRE_SIGNATURES; then
  BODY="$(sed 's/"rules": \[/"rules": [ { "type": "required_signatures" },/' "$RULESET_FILE")"
fi
EXISTING="$(gh api "repos/$REPO/rulesets" --jq '.[] | select(.name=="protect-main") | .id' 2>/dev/null || true)"
if [ -n "$EXISTING" ]; then
  echo "$BODY" | gh api -X PUT "repos/$REPO/rulesets/$EXISTING" --input - >/dev/null \
    && echo "  updated (id $EXISTING)"
else
  echo "$BODY" | gh api -X POST "repos/$REPO/rulesets" --input - >/dev/null \
    && echo "  created" \
    || warn "rulesets need a public repo (or GitHub Pro)"
fi

echo
echo "Done. Check: Settings > Rules, Settings > Environments, Security tab."
