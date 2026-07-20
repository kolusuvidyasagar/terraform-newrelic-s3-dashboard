variable "account_id" {
  type        = number
  description = "New Relic account ID where this dashboard will be created."
}

variable "application_name" {
  type        = string
  description = "Value used to filter on the 'tags.syf:application' attribute (e.g. \"Digital Statements Cloud\")."
}

variable "environment" {
  type        = string
  description = "Value used to filter on the 'tags.syf:environment' attribute (e.g. \"prod\", \"qa\", \"dev\")."
}

variable "dashboard_name" {
  type        = string
  description = "Display name for the dashboard. Defaults to '<application_name> - S3 Golden Signals - <ENVIRONMENT>' when null."
  default     = null
}

variable "since_clause" {
  type        = string
  description = "Relative time window applied to every widget's SINCE clause."
  default     = "1 hour ago"
}

variable "permissions" {
  type        = string
  description = "Dashboard visibility: public_read_write | public_read_only | private."
  default     = "public_read_write"

  validation {
    condition     = contains(["public_read_write", "public_read_only", "private"], var.permissions)
    error_message = "permissions must be one of public_read_write, public_read_only, private."
  }
}

variable "page_name" {
  type        = string
  description = "Name of the dashboard page that holds the golden-signal widgets."
  default     = "S3 Golden Signals"
}
