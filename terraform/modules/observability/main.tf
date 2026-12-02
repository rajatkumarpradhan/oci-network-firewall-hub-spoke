resource "oci_logging_log_group" "network" {
  compartment_id = var.compartment_ocid
  display_name   = "network-flow-logs"
}

resource "oci_logging_log" "flow" {
  for_each           = var.vcn_ids
  display_name       = "flow-${each.key}"
  log_group_id       = oci_logging_log_group.network.id
  log_type           = "SERVICE"
  is_enabled         = true
  retention_duration = 30

  configuration {
    source {
      category    = "all"
      resource    = each.value
      service     = "flowlogs"
      source_type = "OCISERVICE"
    }
  }
}

resource "oci_monitoring_alarm" "firewall_health" {
  compartment_id        = var.compartment_ocid
  display_name          = "network-firewall-dropped-packets"
  is_enabled            = var.is_enabled
  metric_compartment_id = var.compartment_ocid
  namespace             = "oci_network_firewall"
  query                 = "PacketDrop[1m].sum() > 1000"
  severity              = "WARNING"
  pending_duration      = "PT5M"
  destinations          = [var.alarm_topic_id]
  body                  = "Network firewall dropped more than 1000 packets per minute for 5 minutes."
}
