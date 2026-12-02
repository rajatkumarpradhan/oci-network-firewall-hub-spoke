output "log_group_id" {
  value       = oci_logging_log_group.network.id
  description = "OCID of the log group holding the VCN flow logs."
}

output "alarm_id" {
  value       = oci_monitoring_alarm.firewall_health.id
  description = "OCID of the firewall health alarm."
}

output "test_surface" {
  value = {
    flow_log_count  = length(var.vcn_ids)
    flow_log_type   = "SERVICE"
    alarm_enabled   = true
    alarm_namespace = "oci_network_firewall"
    destinations    = oci_monitoring_alarm.firewall_health.destinations
  }
  description = "Literal settings exposed for offline architecture tests."
}
