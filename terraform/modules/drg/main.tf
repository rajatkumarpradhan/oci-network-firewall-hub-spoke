resource "oci_core_drg" "hub_spoke" {
  compartment_id = var.compartment_ocid
  display_name   = "hub-spoke-drg"
}

resource "oci_core_drg_attachment" "vcns" {
  for_each     = var.vcn_ids
  drg_id       = oci_core_drg.hub_spoke.id
  display_name = "attach-${each.key}"

  network_details {
    id   = each.value
    type = "VCN"
  }
}
