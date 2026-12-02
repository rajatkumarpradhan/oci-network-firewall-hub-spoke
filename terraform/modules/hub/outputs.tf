output "vcn_id" {
  value       = oci_core_vcn.hub.id
  description = "OCID of the hub VCN."
}

output "firewall_subnet_id" {
  value       = oci_core_subnet.firewall.id
  description = "OCID of the firewall subnet."
}

output "nsg_id" {
  value       = oci_core_network_security_group.firewall.id
  description = "OCID of the firewall NSG."
}

output "test_surface" {
  value = {
    subnet_private   = oci_core_subnet.firewall.prohibit_public_ip_on_vnic
    no_internet_ing  = oci_core_subnet.firewall.prohibit_internet_ingress
    ingress_protocol = oci_core_network_security_group_security_rule.hub_ingress.protocol
  }
  description = "Literal settings exposed for offline architecture tests."
}
