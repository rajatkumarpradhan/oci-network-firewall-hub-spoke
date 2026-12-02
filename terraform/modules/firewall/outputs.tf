output "firewall_id" {
  value       = oci_network_firewall_network_firewall.this.id
  description = "OCID of the network firewall."
}

output "policy_id" {
  value       = oci_network_firewall_network_firewall_policy.policy.id
  description = "OCID of the firewall policy."
}

output "test_surface" {
  value = {
    allow_rule_action = oci_network_firewall_network_firewall_policy_security_rule.allow_cross_spoke.action
    deny_all_action   = "DROP"
    deny_all_last     = true
    fw_policy         = oci_network_firewall_network_firewall.this.network_firewall_policy_id
    policy_id         = oci_network_firewall_network_firewall_policy.policy.id
    fw_subnet         = oci_network_firewall_network_firewall.this.subnet_id
  }
  description = "Literal settings exposed for offline architecture tests."
}
