# OCI Network Firewall in the hub. The firewall VNIC sits in a hub firewall
# subnet; hub->spoke and spoke->spoke inspection flows in over the DRG.
#
# Provider 9.x models policy contents as separate resources chained to the
# policy (inline blocks were removed), so the rules here are built up with
# position anchors: the allow rule first, the drop-everything-else rule after
# it. Deny-by-default is structural, not an option.

resource "oci_network_firewall_network_firewall_policy" "policy" {
  compartment_id = var.compartment_ocid
  display_name   = "${var.name_prefix}-policy"
  description    = "Deny-by-default inspection policy for hub-spoke traffic"
  freeform_tags  = var.freeform_tags
}

resource "oci_network_firewall_network_firewall_policy_address_list" "spokes" {
  network_firewall_policy_id = oci_network_firewall_network_firewall_policy.policy.id
  name                       = "spoke-vcn-cidrs"
  type                       = "IP"
  addresses                  = var.spoke_cidrs
  description                = "Spoke VCN CIDR ranges that may exchange application traffic"
}

resource "oci_network_firewall_network_firewall_policy_service" "app" {
  network_firewall_policy_id = oci_network_firewall_network_firewall_policy.policy.id
  name                       = "svc-web"
  type                       = "TCP_SERVICE"

  dynamic "port_ranges" {
    for_each = var.allowed_app_ports
    content {
      minimum_port = port_ranges.value
      maximum_port = port_ranges.value
    }
  }
}

resource "oci_network_firewall_network_firewall_policy_security_rule" "allow_cross_spoke" {
  network_firewall_policy_id = oci_network_firewall_network_firewall_policy.policy.id
  name                       = "allow-cross-spoke-apps"
  action                     = "ALLOW"
  inspection                 = "INTRUSION_PREVENTION"

  condition {
    application         = []
    destination_address = [oci_network_firewall_network_firewall_policy_address_list.spokes.name]
    service             = [oci_network_firewall_network_firewall_policy_service.app.name]
    source_address      = [oci_network_firewall_network_firewall_policy_address_list.spokes.name]
    url                 = []
  }
}

resource "oci_network_firewall_network_firewall_policy_security_rule" "deny_all" {
  network_firewall_policy_id = oci_network_firewall_network_firewall_policy.policy.id
  name                       = "deny-everything-else"
  action                     = "DROP"

  condition {
    application         = []
    destination_address = ["0.0.0.0/0"]
    service             = []
    source_address      = ["0.0.0.0/0"]
    url                 = []
  }

  position {
    after_rule = oci_network_firewall_network_firewall_policy_security_rule.allow_cross_spoke.name
  }
}

resource "oci_network_firewall_network_firewall" "this" {
  compartment_id             = var.compartment_ocid
  network_firewall_policy_id = oci_network_firewall_network_firewall_policy.policy.id
  subnet_id                  = var.firewall_subnet_id
  display_name               = "${var.name_prefix}-firewall"
  freeform_tags              = var.freeform_tags
}
