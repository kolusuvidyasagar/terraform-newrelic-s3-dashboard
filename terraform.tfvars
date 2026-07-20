newrelic_default_account_id = 1705020
newrelic_region             = "US"
# newrelic_api_key is sensitive - set it via TF_VAR_newrelic_api_key or a
# secrets manager, do not put it in this file.

dashboards = {
  digital_statements_cloud_prod = {
    account_id       = 1705020
    application_name = "Digital Statements Cloud"
    environment       = "prod"
  }

  # Add one block per additional SYF application - onboarding is config only.
  # example_app_prod = {
  #   account_id       = 1705020
  #   application_name = "Example SYF App"
  #   environment       = "prod"
  # }
}
