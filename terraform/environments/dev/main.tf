module "hub" {
  source = "../../modules/hub"

  compartment_ocid = var.compartment_ocid
  freeform_tags = {
    project = "oci-network-firewall-hub-spoke"
    track   = "flagship"
  }
}

module "spoke_a" {
  source = "../../modules/spoke"

  compartment_ocid = var.compartment_ocid
  name             = "a"
  spoke_cidr       = var.spoke_a_cidr
  app_subnet_cidr  = cidrsubnet(var.spoke_a_cidr, 8, 10)
}

module "spoke_b" {
  source = "../../modules/spoke"

  compartment_ocid = var.compartment_ocid
  name             = "b"
  spoke_cidr       = var.spoke_b_cidr
  app_subnet_cidr  = cidrsubnet(var.spoke_b_cidr, 8, 10)
}

module "drg" {
  source = "../../modules/drg"

  compartment_ocid = var.compartment_ocid
  vcn_ids = {
    hub     = module.hub.vcn_id
    spoke-a = module.spoke_a.vcn_id
    spoke-b = module.spoke_b.vcn_id
  }
}

module "firewall" {
  source = "../../modules/firewall"

  compartment_ocid   = var.compartment_ocid
  name_prefix        = var.name_prefix
  firewall_subnet_id = module.hub.firewall_subnet_id
  spoke_cidrs        = [var.spoke_a_cidr, var.spoke_b_cidr]
  freeform_tags      = var.freeform_tags
}

module "dns" {
  source = "../../modules/dns"

  compartment_ocid = var.compartment_ocid
  vcn_ids = {
    spoke-a = module.spoke_a.vcn_id
    spoke-b = module.spoke_b.vcn_id
  }
}

module "observability" {
  source = "../../modules/observability"

  compartment_ocid = var.compartment_ocid
  vcn_ids = {
    hub     = module.hub.vcn_id
    spoke-a = module.spoke_a.vcn_id
    spoke-b = module.spoke_b.vcn_id
  }
  firewall_id    = module.firewall.firewall_id
  alarm_topic_id = var.alarm_topic_ocid
}
