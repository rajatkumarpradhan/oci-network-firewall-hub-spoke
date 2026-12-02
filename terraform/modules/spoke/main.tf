resource "oci_core_vcn" "spoke" {
  compartment_id = var.compartment_ocid
  cidr_blocks    = [var.spoke_cidr]
  display_name   = "spoke-${var.name}-vcn"
  dns_label      = replace(var.name, "-", "")
  freeform_tags  = var.freeform_tags
}

resource "oci_core_subnet" "app" {
  compartment_id             = var.compartment_ocid
  vcn_id                     = oci_core_vcn.spoke.id
  cidr_block                 = var.app_subnet_cidr
  display_name               = "spoke-${var.name}-app"
  dns_label                  = "app"
  prohibit_public_ip_on_vnic = true
  prohibit_internet_ingress  = true
  freeform_tags              = var.freeform_tags
}

resource "oci_core_network_security_group" "app" {
  compartment_id = var.compartment_ocid
  vcn_id         = oci_core_vcn.spoke.id
  display_name   = "spoke-${var.name}-app-nsg"
  freeform_tags  = var.freeform_tags
}

resource "oci_core_network_security_group_security_rule" "app_ingress" {
  network_security_group_id = oci_core_network_security_group.app.id
  direction                 = "INGRESS"
  protocol                  = "all"
  source                    = var.spoke_cidr
  source_type               = "CIDR_BLOCK"
  description               = "Spoke-internal app traffic; cross-spoke traffic arrives via the hub firewall"
}
