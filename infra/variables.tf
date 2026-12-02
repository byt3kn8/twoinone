variable "resource_group_name" {
  description = "Resource group made by bootstrap.sh. The pipeline identity can only change this group."
  type        = string
  default     = "rg-twoinone"
}

variable "location" {
  description = "Azure region. South Africa North is the closest region to Kenya."
  type        = string
  default     = "southafricanorth"
}

variable "postgres_location" {
  description = "Region for the Postgres server only. Same as location unless that region has no capacity for our size (it failed in South Africa North on 2026-12-02). Moving data to another region is a cross-border transfer under the Kenya DPA."
  type        = string
  # South Africa North failed twice with RegionalAllocationFailed (2026-12-02).
  # UAE North is the closest region offering B1ms to this subscription.
  default = "uaenorth"
}

variable "deployer_name" {
  description = "Display name of the prod (apply) app registration. It becomes the Postgres Entra admin (the migrator)."
  type        = string
  default     = "twoinone-github-apply"
}

variable "deployer_object_id" {
  description = "Object id of the prod (apply) service principal. bootstrap.sh prints it; set as the AZURE_DEPLOYER_OBJECT_ID GitHub variable."
  type        = string
}

variable "monthly_budget" {
  description = "Monthly budget in your Azure billing currency (AUD if your account is Australian). About KES 3,000 is roughly AUD 35 or USD 23."
  type        = number
  default     = 35
}

variable "budget_start_date" {
  description = "First day of the first budget month, in RFC 3339 format."
  type        = string
  default     = "2026-12-01T00:00:00Z"
}

variable "budget_alert_email" {
  description = "Where budget alerts go. Set as a GitHub Actions variable, not in code."
  type        = string
}

variable "tags" {
  description = "Tags on every resource."
  type        = map(string)
  default = {
    project    = "twoinone"
    phase      = "1-pilot"
    managed_by = "terraform"
  }
}
