output "drg_id" {
  value       = module.drg.drg_id
  description = "OCID of the hub-spoke DRG."
}

output "firewall_id" {
  value       = module.firewall.firewall_id
  description = "OCID of the network firewall."
}

output "policy_id" {
  value       = module.firewall.policy_id
  description = "OCID of the firewall policy."
}

output "alarm_id" {
  value       = module.observability.alarm_id
  description = "OCID of the firewall alarm."
}
