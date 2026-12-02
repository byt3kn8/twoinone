# Sprint 1: empty foundations for Twoinone v0.1 (first real plan: Azure bootstrap done 2026-11-30).
# Resource group (made by bootstrap), Key Vault, Postgres, Container Apps
# environment, logs and a budget. No app is deployed yet (that is Sprint 4).

data "azurerm_client_config" "current" {}

data "azurerm_resource_group" "main" {
  name = var.resource_group_name
}

locals {
  # Short, stable suffix so globally unique names do not clash.
  suffix = substr(sha1(data.azurerm_client_config.current.subscription_id), 0, 6)
}

# ---------- Logs and monitoring ----------

resource "azurerm_log_analytics_workspace" "main" {
  name                = "log-twoinone"
  location            = var.location
  resource_group_name = data.azurerm_resource_group.main.name
  sku                 = "PerGB2018"
  retention_in_days   = 30
  # Hard cap on ingestion so a logging bug cannot run up a bill.
  daily_quota_gb = 0.5
  tags           = var.tags
}

resource "azurerm_application_insights" "main" {
  name                = "appi-twoinone"
  location            = var.location
  resource_group_name = data.azurerm_resource_group.main.name
  workspace_id        = azurerm_log_analytics_workspace.main.id
  application_type    = "other"
  tags                = var.tags
}

# ---------- Key Vault ----------

resource "azurerm_key_vault" "main" {
  #checkov:skip=CKV2_AZURE_32:Private endpoint needs a VNet, deferred to Phase 2 for cost. Public network access is disabled instead.
  name                = "kv-twoinone-${local.suffix}"
  location            = var.location
  resource_group_name = data.azurerm_resource_group.main.name
  tenant_id           = data.azurerm_client_config.current.tenant_id
  sku_name            = "standard"

  # Access by Azure roles (least privilege), not vault access policies.
  rbac_authorization_enabled = true
  purge_protection_enabled   = true
  soft_delete_retention_days = 7

  # Closed to the internet for now. Sprint 4 decides how the API reaches it.
  public_network_access_enabled = false
  network_acls {
    default_action = "Deny"
    bypass         = "AzureServices"
  }

  tags = var.tags
}

# ---------- PostgreSQL ----------

resource "azurerm_postgresql_flexible_server" "main" {
  #checkov:skip=CKV_AZURE_136:Geo-redundant backup roughly doubles backup cost; 7-day local point-in-time restore is enough for the pilot.
  #checkov:skip=CKV_AZURE_68:No VNet in v0.1 to keep cost down. Public endpoint has no firewall rules, so nothing can connect yet; Sprint 4 adds access.
  #checkov:skip=CKV2_AZURE_57:Private endpoint needs a VNet, deferred to Phase 2 for cost. No firewall rules and Entra-only sign-in until then.
  # Region code in the name: Azure kept the old name reserved in South
  # Africa North after the failed create, so the server needs a new one.
  name                = "psql-twoinone-uaen-${local.suffix}"
  location            = var.postgres_location
  resource_group_name = data.azurerm_resource_group.main.name
  version             = "16"

  # Smallest burstable size. Free for 12 months on a new Azure account.
  sku_name     = "B_Standard_B1ms"
  storage_mb   = 32768
  storage_tier = "P4"

  backup_retention_days        = 7
  geo_redundant_backup_enabled = false

  # Entra ID sign-in only. No database passwords exist to leak.
  authentication {
    active_directory_auth_enabled = true
    password_auth_enabled         = false
    tenant_id                     = data.azurerm_client_config.current.tenant_id
  }

  public_network_access_enabled = true

  tags = var.tags

  lifecycle {
    # Azure picks the zone; do not fight it on later applies.
    ignore_changes = [zone]
  }
}

# The prod (apply) pipeline identity is the Entra admin. Its object id comes
# in as a variable, so the read-only dev identity sees the same plan.
# It runs migrations (the "migrator" role). The API gets its own least-privilege role in Sprint 4.
resource "azurerm_postgresql_flexible_server_active_directory_administrator" "deployer" {
  server_name         = azurerm_postgresql_flexible_server.main.name
  resource_group_name = data.azurerm_resource_group.main.name
  tenant_id           = data.azurerm_client_config.current.tenant_id
  object_id           = var.deployer_object_id
  principal_name      = var.deployer_name
  principal_type      = "ServicePrincipal"
}

resource "azurerm_postgresql_flexible_server_configuration" "tls" {
  name      = "ssl_min_protocol_version"
  server_id = azurerm_postgresql_flexible_server.main.id
  value     = "TLSv1.2"
}

resource "azurerm_postgresql_flexible_server_configuration" "log_connections" {
  name      = "log_connections"
  server_id = azurerm_postgresql_flexible_server.main.id
  value     = "on"
}

resource "azurerm_postgresql_flexible_server_configuration" "log_disconnections" {
  name      = "log_disconnections"
  server_id = azurerm_postgresql_flexible_server.main.id
  value     = "on"
}

# One small server, two databases, to keep cost down (see engineering plan).
resource "azurerm_postgresql_flexible_server_database" "env" {
  for_each  = toset(["staging", "prod"])
  name      = "twoinone_${each.key}"
  server_id = azurerm_postgresql_flexible_server.main.id
  charset   = "UTF8"
  collation = "en_US.utf8"

  lifecycle {
    # Never let Terraform drop a database with farm records in it.
    prevent_destroy = true
  }
}

# ---------- Container Apps environment ----------

resource "azurerm_container_app_environment" "main" {
  name                       = "cae-twoinone"
  location                   = var.location
  resource_group_name        = data.azurerm_resource_group.main.name
  log_analytics_workspace_id = azurerm_log_analytics_workspace.main.id
  tags                       = var.tags

  lifecycle {
    # Azure adds a default "Consumption" workload profile after creation.
    # Without this, every plan tries to remove it.
    ignore_changes = [workload_profile]
  }
}

# ---------- Budget alert (about KES 3,000 a month) ----------

resource "azurerm_consumption_budget_resource_group" "main" {
  name              = "budget-twoinone-monthly"
  resource_group_id = data.azurerm_resource_group.main.id
  amount            = var.monthly_budget
  time_grain        = "Monthly"

  time_period {
    start_date = var.budget_start_date
  }

  notification {
    enabled        = true
    threshold      = 80
    operator       = "GreaterThan"
    threshold_type = "Forecasted"
    contact_emails = [var.budget_alert_email]
  }

  notification {
    enabled        = true
    threshold      = 100
    operator       = "GreaterThan"
    threshold_type = "Actual"
    contact_emails = [var.budget_alert_email]
  }

  lifecycle {
    ignore_changes = [time_period]
  }
}
