output "drg_id" {
  value       = oci_core_drg.hub_spoke.id
  description = "OCID of the DRG."
}

output "attachment_ids" {
  value       = { for k, a in oci_core_drg_attachment.vcns : k => a.id }
  description = "Map of attachment name to OCID."
}

output "test_surface" {
  value = {
    attachment_count = length(oci_core_drg_attachment.vcns)
    attachment_types = [for a in oci_core_drg_attachment.vcns : a.network_details[0].type]
    drg_id           = oci_core_drg.hub_spoke.id
  }
  description = "Literal settings exposed for offline architecture tests."
}
