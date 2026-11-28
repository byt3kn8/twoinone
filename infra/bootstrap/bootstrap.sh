#!/usr/bin/env bash
# One-time Azure setup for Twoinone. Run it yourself in Azure Cloud Shell
# (Bash), signed in as the subscription owner. Safe to re-run.
#
# It creates the few things Terraform cannot create for itself:
#   1. rg-twoinone           the resource group Terraform manages
#   2. rg-twoinone-tfstate   a storage account for Terraform state
#   3. twoinone-github       an app registration GitHub Actions signs in as,
#                            with OIDC federated credentials (no secrets)
#
# Least privilege: the pipeline gets Contributor on rg-twoinone only, and
# blob access on the state container only. It cannot touch anything else.

set -euo pipefail

REPO="byt3kn8/twoinone"
LOCATION="southafricanorth"
RG="rg-twoinone"
STATE_RG="rg-twoinone-tfstate"
APP_NAME="twoinone-github"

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

# 3. App registration for GitHub Actions
APP_ID="$(az ad app list --display-name "$APP_NAME" --query '[0].appId' -o tsv)"
if [ -z "$APP_ID" ]; then
  APP_ID="$(az ad app create --display-name "$APP_NAME" --query appId -o tsv)"
fi
SP_ID="$(az ad sp list --filter "appId eq '$APP_ID'" --query '[0].id' -o tsv)"
if [ -z "$SP_ID" ]; then
  SP_ID="$(az ad sp create --id "$APP_ID" --query id -o tsv)"
fi

add_cred() { # name subject
  if ! az ad app federated-credential list --id "$APP_ID" --query "[?name=='$1']" -o tsv | grep -q .; then
    az ad app federated-credential create --id "$APP_ID" --parameters "{
      \"name\": \"$1\",
      \"issuer\": \"https://token.actions.githubusercontent.com\",
      \"subject\": \"$2\",
      \"audiences\": [\"api://AzureADTokenExchange\"]
    }" -o none
  fi
}
add_cred "github-pr"         "repo:${REPO}:pull_request"
add_cred "github-production" "repo:${REPO}:environment:production"

# Role assignments, each scoped as narrowly as possible.
az role assignment create --assignee-object-id "$SP_ID" --assignee-principal-type ServicePrincipal \
  --role Contributor --scope "/subscriptions/$SUBSCRIPTION_ID/resourceGroups/$RG" -o none
az role assignment create --assignee-object-id "$SP_ID" --assignee-principal-type ServicePrincipal \
  --role "Storage Blob Data Contributor" \
  --scope "/subscriptions/$SUBSCRIPTION_ID/resourceGroups/$STATE_RG/providers/Microsoft.Storage/storageAccounts/$STATE_SA/blobServices/default/containers/tfstate" -o none

cat <<EOF

Done. Add these as GitHub Actions *variables* (Settings > Secrets and
variables > Actions > Variables). They are ids, not secrets:

  AZURE_CLIENT_ID        $APP_ID
  AZURE_TENANT_ID        $TENANT_ID
  AZURE_SUBSCRIPTION_ID  $SUBSCRIPTION_ID
  TFSTATE_RG             $STATE_RG
  TFSTATE_ACCOUNT        $STATE_SA
  BUDGET_ALERT_EMAIL     (the email that should get cost alerts)

Then create a GitHub environment called "production" with yourself as a
required reviewer, so every apply waits for your approval.
EOF
