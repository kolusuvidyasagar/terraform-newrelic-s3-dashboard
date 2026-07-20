variable "newrelic_api_key" {
  type        = string
  description = "New Relic User API key (NRAK-...). Pass via TF_VAR_newrelic_api_key or a secrets manager - never commit it."
  sensitive   = true
}

variable "newrelic_region" {
  type        = string
  description = "New Relic account region."
  default     = "US"
}

variable "newrelic_default_account_id" {
  type        = number
  description = "Fallback New Relic account ID for the provider block."
}

# One entry per SYF application/environment that needs an S3 golden-signals
# dashboard. Add a new map entry to onboard another application - no other
# code changes are required.
variable "dashboards" {
  description = "Map of S3 golden-signal dashboards to create, keyed by a unique short name."
  type = map(object({
    account_id        = number
    application_name  = string # value of tags.syf:application
    environment       = string # value of tags.syf:environment
    dashboard_name    = optional(string)
    since_clause      = optional(string, "1 hour ago")
    permissions       = optional(string, "public_read_write")
  }))

  default = {}
}
