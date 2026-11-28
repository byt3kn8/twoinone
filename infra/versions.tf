terraform {
  required_version = ">= 1.9.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 5.15"
    }
  }

  # State lives in the storage account made by bootstrap/bootstrap.sh.
  # The pipeline passes the account details with -backend-config.
  backend "azurerm" {
    use_oidc         = true
    use_azuread_auth = true
  }
}

provider "azurerm" {
  features {
    key_vault {
      # Never purge a deleted vault automatically. Recover it instead.
      purge_soft_delete_on_destroy = false
    }
  }
  # Use Entra ID (not storage keys) everywhere.
  storage_use_azuread = true
  # bootstrap.sh registers resource providers; the pipeline has no rights to.
  resource_provider_registrations = "none"
}
