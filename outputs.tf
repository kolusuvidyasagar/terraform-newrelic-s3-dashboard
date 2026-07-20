output "dashboards" {
  description = "GUID and permalink for every dashboard created, keyed by the same key used in var.dashboards."
  value = {
    for key, mod in module.s3_golden_signals_dashboard :
    key => {
      guid      = mod.dashboard_guid
      permalink = mod.dashboard_permalink
      name      = mod.dashboard_name
    }
  }
}
