resource "oci_core_vcn" "hub" {
  compartment_id = var.compartment_ocid
  cidr_blocks    = [var.hub_cidr]
  display_name   = "hub-vcn"
  dns_label      = "hub"
  freeform_tags  = var.freeform_tags
}

resource "oci_core_subnet" "firewall" {
  compartment_id             = var.compartment_ocid
  vcn_id                     = oci_core_vcn.hub.id
  cidr_block                 = var.firewall_subnet_cidr
  display_name               = "firewall-subnet"
  dns_label                  = "fw"
  prohibit_public_ip_on_vnic = true
  prohibit_internet_ingress  = true
  freeform_tags              = var.freeform_tags
}

resource "oci_core_network_security_group" "firewall" {
  compartment_id = var.compartment_ocid
  vcn_id         = oci_core_vcn.hub.id
  display_name   = "firewall-nsg"
  freeform_tags  = var.freeform_tags
}

resource "oci_core_network_security_group_security_rule" "hub_ingress" {
  network_security_group_id = oci_core_network_security_group.firewall.id
  direction                 = "INGRESS"
  protocol                  = "all"
  source                    = var.hub_cidr
  source_type               = "CIDR_BLOCK"
  description               = "Hub-internal traffic to the firewall endpoint"
}
