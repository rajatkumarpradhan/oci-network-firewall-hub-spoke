resource "oci_dns_view" "private" {
  for_each       = var.vcn_ids
  compartment_id = var.compartment_ocid
  display_name   = "view-${each.key}"
  scope          = "PRIVATE"
}

resource "oci_dns_zone" "internal" {
  for_each       = var.vcn_ids
  compartment_id = var.compartment_ocid
  name           = var.zones[0]
  zone_type      = "PRIMARY"
  scope          = "PRIVATE"
  view_id        = oci_dns_view.private[each.key].id
}
