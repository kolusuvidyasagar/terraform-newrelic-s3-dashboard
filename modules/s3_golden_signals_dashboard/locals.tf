locals {
  dashboard_name = coalesce(
    var.dashboard_name,
    "${var.application_name} - S3 Golden Signals - ${upper(var.environment)}"
  )

  # Shared WHERE clause reused by every widget query.
  base_where = "WHERE `tags.syf:application` = '${var.application_name}' AND `tags.syf:environment` = '${var.environment}' AND `aws.s3.BucketName` IS NOT NULL"

  # --- Widget NRQL definitions ---------------------------------------------
  # Each local is named nrql_<widget> so it's easy to match back to the
  # "title" used for that widget further down in line_widgets.

  # 1. Total request volume across all buckets for the app/env.
  nrql_total_requests = <<-NRQL
    SELECT sum(`aws.s3.AllRequests`) AS 'Requests' FROM Metric
    ${local.base_where}
    TIMESERIES SINCE ${var.since_clause}
  NRQL

  # 2. GET requests, broken out per bucket.
  nrql_get_requests_by_bucket = <<-NRQL
    SELECT sum(`aws.s3.GetRequests`) FROM Metric
    ${local.base_where}
    FACET aws.s3.BucketName
    TIMESERIES SINCE ${var.since_clause}
  NRQL

  # 3. PUT requests, broken out per bucket.
  nrql_put_requests_by_bucket = <<-NRQL
    SELECT sum(`aws.s3.PutRequests`) FROM Metric
    ${local.base_where}
    FACET aws.s3.BucketName
    TIMESERIES SINCE ${var.since_clause}
  NRQL

  # 4. Bytes uploaded vs downloaded, all buckets combined.
  nrql_bytes_uploaded_vs_downloaded = <<-NRQL
    SELECT sum(`aws.s3.BytesUploaded`), sum(`aws.s3.BytesDownloaded`) FROM Metric
    ${local.base_where}
    TIMESERIES SINCE ${var.since_clause}
  NRQL

  # 5. NEW - DELETE requests, broken out per bucket.
  nrql_delete_requests_by_bucket = <<-NRQL
    SELECT sum(`aws.s3.DeleteRequests`) FROM Metric
    ${local.base_where}
    FACET aws.s3.BucketName
    TIMESERIES SINCE ${var.since_clause}
  NRQL

  # 6. NEW - end-to-end request latency (CloudWatch aws.s3.TotalRequestLatency).
  nrql_total_request_latency = <<-NRQL
    SELECT average(`aws.s3.TotalRequestLatency`) FROM Metric
    ${local.base_where}
    TIMESERIES SINCE ${var.since_clause}
  NRQL

  # 7. Error rate as a percentage of all requests.
  nrql_error_rate_pct = <<-NRQL
    SELECT (
      (sum(`aws.s3.4xxErrors`) + sum(`aws.s3.5xxErrors`))
      / sum(`aws.s3.AllRequests`)
    ) * 100 AS 'Error Rate %' FROM Metric
    ${local.base_where}
    TIMESERIES SINCE ${var.since_clause}
  NRQL

  # 8. 4xx client errors, all buckets combined.
  nrql_4xx_client_errors = <<-NRQL
    SELECT sum(`aws.s3.4xxErrors`) AS '4xx Errors' FROM Metric
    ${local.base_where}
    TIMESERIES SINCE ${var.since_clause}
  NRQL

  # 9. 5xx server errors, all buckets combined.
  nrql_5xx_server_errors = <<-NRQL
    SELECT sum(`aws.s3.5xxErrors`) AS '5xx Errors' FROM Metric
    ${local.base_where}
    TIMESERIES SINCE ${var.since_clause}
  NRQL

  # 10. NEW - single-glance summary: requests + 4xx + 5xx together.
  nrql_req_error_summary = <<-NRQL
    SELECT
      sum(`aws.s3.AllRequests`) AS 'Requests',
      sum(`aws.s3.4xxErrors`) AS '4xx',
      sum(`aws.s3.5xxErrors`) AS '5xx'
    FROM Metric
    ${local.base_where}
    TIMESERIES SINCE ${var.since_clause}
  NRQL

  # 11. Average first-byte latency, all buckets combined.
  nrql_first_byte_latency = <<-NRQL
    SELECT average(`aws.s3.FirstByteLatency`) FROM Metric
    ${local.base_where}
    TIMESERIES SINCE ${var.since_clause}
  NRQL

  # 12. NEW - top 10 buckets ranked by combined 4xx/5xx error volume.
  nrql_top10_errors_by_bucket = <<-NRQL
    SELECT
      sum(`aws.s3.4xxErrors`) AS '4xx Errors',
      sum(`aws.s3.5xxErrors`) AS '5xx Errors'
    FROM Metric
    ${local.base_where}
    FACET aws.s3.BucketName
    LIMIT 10
    TIMESERIES SINCE ${var.since_clause}
  NRQL

  # 13. NEW - request volume broken out by HTTP verb (GET/PUT/LIST/DELETE/HEAD/POST).
  # NOTE: ported as-provided with LIMIT 10 but no FACET, so it currently
  # renders one combined series rather than a ranked "top 10". Add
  # `FACET aws.s3.BucketName` here if you want it faceted per bucket.
  nrql_all_requests_by_type = <<-NRQL
    SELECT
      sum(`aws.s3.GetRequests`) AS 'GET',
      sum(`aws.s3.PutRequests`) AS 'PUT',
      sum(`aws.s3.ListRequests`) AS 'LIST',
      sum(`aws.s3.DeleteRequests`) AS 'DELETE',
      sum(`aws.s3.HeadRequests`) AS 'HEAD',
      sum(`aws.s3.PostRequests`) AS 'POST'
    FROM Metric
    ${local.base_where}
    LIMIT 10
    TIMESERIES SINCE ${var.since_clause}
  NRQL

  # 14. NEW - top 10 buckets ranked by bytes uploaded/downloaded.
  nrql_top10_bytes_by_bucket = <<-NRQL
    SELECT
      sum(`aws.s3.BytesUploaded`) AS 'Bytes Uploaded',
      sum(`aws.s3.BytesDownloaded`) AS 'Bytes Downloaded'
    FROM Metric
    ${local.base_where}
    FACET aws.s3.BucketName
    LIMIT 10
    TIMESERIES SINCE ${var.since_clause}
  NRQL

  # 15. SLI availability %.
  nrql_sli_status = <<-NRQL
    SELECT 100 * (
      1 - (
        (sum(`aws.s3.4xxErrors`) + sum(`aws.s3.5xxErrors`))
        / sum(`aws.s3.AllRequests`)
      )
    ) AS 'SLI Availability %' FROM Metric
    ${local.base_where}
    TIMESERIES SINCE ${var.since_clause}
  NRQL

  # --- Grid layout: 3 widgets per row, width 4 / height 3 on a 12-wide grid.
  # "title" is what actually shows on the dashboard - kept short and plain
  # so anyone opening it understands each panel without reading NRQL.

  line_widgets = [
    { title = "Total Requests",                    nrql = local.nrql_total_requests,           row = 1,  column = 1, width = 4, height = 3 },
    { title = "Get Requests by Bucket",             nrql = local.nrql_get_requests_by_bucket,    row = 1,  column = 5, width = 4, height = 3 },
    { title = "Put Requests by Bucket",             nrql = local.nrql_put_requests_by_bucket,    row = 1,  column = 9, width = 4, height = 3 },

    { title = "Bytes Uploaded vs Downloaded",       nrql = local.nrql_bytes_uploaded_vs_downloaded, row = 4, column = 1, width = 4, height = 3 },
    { title = "Delete Requests by Bucket",          nrql = local.nrql_delete_requests_by_bucket, row = 4,  column = 5, width = 4, height = 3 },
    { title = "Total Request Latency",              nrql = local.nrql_total_request_latency,     row = 4,  column = 9, width = 4, height = 3 },

    { title = "Error Rate %",                       nrql = local.nrql_error_rate_pct,            row = 7,  column = 1, width = 4, height = 3 },
    { title = "4xx Client Errors",                  nrql = local.nrql_4xx_client_errors,         row = 7,  column = 5, width = 4, height = 3 },
    { title = "5xx Server Errors",                  nrql = local.nrql_5xx_server_errors,         row = 7,  column = 9, width = 4, height = 3 },

    { title = "Request & Error Summary",            nrql = local.nrql_req_error_summary,         row = 10, column = 1, width = 4, height = 3 },
    { title = "First Byte Latency",                 nrql = local.nrql_first_byte_latency,        row = 10, column = 5, width = 4, height = 3 },
    { title = "Top 10 Errors by Bucket",             nrql = local.nrql_top10_errors_by_bucket,    row = 10, column = 9, width = 4, height = 3 },

    { title = "Requests by Type (GET/PUT/LIST/DELETE/HEAD/POST)", nrql = local.nrql_all_requests_by_type, row = 13, column = 1, width = 4, height = 3 },
    { title = "Top 10 Buckets by Bytes Transferred", nrql = local.nrql_top10_bytes_by_bucket,     row = 13, column = 5, width = 4, height = 3 },
    { title = "SLI Status",                          nrql = local.nrql_sli_status,                row = 13, column = 9, width = 4, height = 3 },
  ]
}
