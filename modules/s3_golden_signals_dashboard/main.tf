resource "newrelic_one_dashboard" "s3_golden_signals" {
  name        = local.dashboard_name
  permissions = var.permissions
  account_id  = var.account_id

  page {
    name = var.page_name

    dynamic "widget_line" {
      for_each = { for w in local.line_widgets : w.title => w }

      content {
        title  = widget_line.value.title
        row    = widget_line.value.row
        column = widget_line.value.column
        width  = widget_line.value.width
        height = widget_line.value.height

        nrql_query {
          account_id = var.account_id
          query      = widget_line.value.nrql
        }
      }
    }
  }
}
