terraform {
  required_version = ">= 1.5.0"

  required_providers {
    newrelic = {
      source  = "newrelic/newrelic"
      version = "~> 3.0"
    }
  }
}

provider "newrelic" {
  api_key    = var.newrelic_api_key
  region     = var.newrelic_region
  account_id = var.newrelic_default_account_id
}
