output "dashboard_guid" {
  description = "GUID of the created New Relic dashboard."
  value       = newrelic_one_dashboard.s3_golden_signals.guid
}

output "dashboard_permalink" {
  description = "Direct URL to the created dashboard."
  value       = newrelic_one_dashboard.s3_golden_signals.permalink
}

output "dashboard_name" {
  description = "Resolved display name of the dashboard."
  value       = local.dashboard_name
}
