#!/usr/bin/env bash
# One-time Azure setup for Twoinone. Run it yourself in Azure Cloud Shell
# (Bash), signed in as the subscription owner. Safe to re-run.
#
# It creates the few things Terraform cannot create for itself:
#   1. rg-twoinone           the resource group Terraform manages
#   2. rg-twoinone-tfstate   a storage account for Terraform state
#   3. two app registrations GitHub Actions signs in as, with OIDC
#      federated credentials (no secrets):
#        twoinone-github-plan   GitHub env "dev":  Reader on Azure, for PR plans
#        twoinone-github-apply  GitHub env "prod": Contributor, for applies
#
# Least privilege: the apply identity gets Contributor on rg-twoinone only,
# and blob access on the state container only. The plan identity can only
# read Azure, but it can write the state container: Terraform must lock
# state (a blob lease, which is a write) and create the empty state file on
# the very first run. Neither can assign roles or touch anything else.

set -euo pipefail

REPO="byt3kn8/twoinone"
# GitHub puts this in the OIDC token's "sub" claim. It includes the owner and
# repo *ids* (not just names), so if the repo is ever renamed or deleted and
# someone re-creates a repo with the same name, their tokens will not match.
# Find the ids with: curl -s https://api.github.com/repos/byt3kn8/twoinone
OIDC_REPO="repo:byt3kn8@62249915/twoinone@1476057185"
LOCATION="southafricanorth"
RG="rg-twoinone"
STATE_RG="rg-twoinone-tfstate"
PLAN_APP="twoinone-github-plan"
APPLY_APP="twoinone-github-apply"

SUBSCRIPTION_ID="$(az account show --query id -o tsv)"
TENANT_ID="$(az account show --query tenantId -o tsv)"
SUFFIX="$(echo -n "$SUBSCRIPTION_ID" | sha1sum | cut -c1-6)"
STATE_SA="sttwoinonetf${SUFFIX}"

echo "Subscription: $SUBSCRIPTION_ID"

# 0. Resource providers. The pipeline only has rights on one resource group,
#    so it cannot register these itself.
for ns in Microsoft.App Microsoft.DBforPostgreSQL Microsoft.KeyVault \
          Microsoft.OperationalInsights Microsoft.Insights Microsoft.Consumption Microsoft.Storage; do
  az provider register --namespace "$ns" -o none
done

# 1. Resource groups
az group create -n "$RG" -l "$LOCATION" -o none
az group create -n "$STATE_RG" -l "$LOCATION" -o none

# 2. State storage: Entra-only access, TLS 1.2, no public blobs, versioning.
az storage account create -n "$STATE_SA" -g "$STATE_RG" -l "$LOCATION" \
  --sku Standard_LRS --kind StorageV2 --min-tls-version TLS1_2 \
  --allow-blob-public-access false --allow-shared-key-access false -o none
az storage account blob-service-properties update -n "$STATE_SA" -g "$STATE_RG" \
  --enable-versioning true --enable-delete-retention true --delete-retention-days 14 -o none
az storage container-rm create -n tfstate --storage-account "$STATE_SA" -g "$STATE_RG" -o none

# 3. App registrations. Each one trusts exactly one OIDC "subject", so only
#    jobs in that GitHub environment can sign in as it.
ensure_app() { # display-name -> prints appId
  local id
  id="$(az ad app list --display-name "$1" --query '[0].appId' -o tsv)"
  if [ -z "$id" ]; then
    id="$(az ad app create --display-name "$1" --query appId -o tsv)"
  fi
  echo "$id"
}
ensure_sp() { # appId -> prints the service principal's object id
  local id
  id="$(az ad sp list --filter "appId eq '$1'" --query '[0].id' -o tsv)"
  if [ -z "$id" ]; then
    id="$(az ad sp create --id "$1" --query id -o tsv)"
  fi
  echo "$id"
}
add_cred() { # appId name subject  (creates, or fixes the subject if it changed)
  local params current
  params="{
      \"name\": \"$2\",
      \"issuer\": \"https://token.actions.githubusercontent.com\",
      \"subject\": \"$3\",
      \"audiences\": [\"api://AzureADTokenExchange\"]
    }"
  current="$(az ad app federated-credential list --id "$1" --query "[?name=='$2'].subject | [0]" -o tsv)"
  if [ -z "$current" ]; then
    az ad app federated-credential create --id "$1" --parameters "$params" -o none
  elif [ "$current" != "$3" ]; then
    echo "Updating $2 subject to $3"
    az ad app federated-credential update --id "$1" --federated-credential-id "$2" --parameters "$params" -o none
  fi
}
assign() { # principal-object-id role scope
  az role assignment create --assignee-object-id "$1" --assignee-principal-type ServicePrincipal \
    --role "$2" --scope "$3" -o none
}

RG_SCOPE="/subscriptions/$SUBSCRIPTION_ID/resourceGroups/$RG"
STATE_SCOPE="/subscriptions/$SUBSCRIPTION_ID/resourceGroups/$STATE_RG/providers/Microsoft.Storage/storageAccounts/$STATE_SA/blobServices/default/containers/tfstate"

PLAN_APP_ID="$(ensure_app "$PLAN_APP")"
PLAN_SP_ID="$(ensure_sp "$PLAN_APP_ID")"
add_cred "$PLAN_APP_ID" "github-env-dev" "${OIDC_REPO}:environment:dev"
assign "$PLAN_SP_ID" "Reader" "$RG_SCOPE"
# Blob write on the state container only: needed to lock state and create
# it on first run. Trade-off recorded in docs/threat-model.md.
assign "$PLAN_SP_ID" "Storage Blob Data Contributor" "$STATE_SCOPE"

APPLY_APP_ID="$(ensure_app "$APPLY_APP")"
APPLY_SP_ID="$(ensure_sp "$APPLY_APP_ID")"
add_cred "$APPLY_APP_ID" "github-env-prod" "${OIDC_REPO}:environment:prod"
assign "$APPLY_SP_ID" "Contributor" "$RG_SCOPE"
assign "$APPLY_SP_ID" "Storage Blob Data Contributor" "$STATE_SCOPE"

cat <<EOF

Done. Now, on your laptop (not Cloud Shell), in the repo folder, run the
lines below. They are ids, not secrets, so they go in as GitHub variables.
Run scripts/github-settings.sh first, so the dev and prod environments exist.

  # Shared by both environments
  gh variable set AZURE_TENANT_ID          --body "$TENANT_ID"
  gh variable set AZURE_SUBSCRIPTION_ID    --body "$SUBSCRIPTION_ID"
  gh variable set TFSTATE_RG               --body "$STATE_RG"
  gh variable set TFSTATE_ACCOUNT          --body "$STATE_SA"
  gh variable set AZURE_DEPLOYER_OBJECT_ID --body "$APPLY_SP_ID"
  gh variable set BUDGET_ALERT_EMAIL       --body "<your email>"

  # One identity per environment
  gh variable set AZURE_CLIENT_ID --env dev  --body "$PLAN_APP_ID"
  gh variable set AZURE_CLIENT_ID --env prod --body "$APPLY_APP_ID"
EOF
