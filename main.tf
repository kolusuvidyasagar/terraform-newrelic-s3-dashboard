module "s3_golden_signals_dashboard" {
  source = "./modules/s3_golden_signals_dashboard"

  for_each = var.dashboards

  account_id        = each.value.account_id
  application_name  = each.value.application_name
  environment       = each.value.environment
  dashboard_name    = each.value.dashboard_name
  since_clause      = each.value.since_clause
  permissions       = each.value.permissions
}
