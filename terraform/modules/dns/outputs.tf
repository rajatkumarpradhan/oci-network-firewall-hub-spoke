output "view_ids" {
  value       = { for k, v in oci_dns_view.private : k => v.id }
  description = "Map of VCN name to private view OCID."
}

output "test_surface" {
  value = {
    view_count  = length(oci_dns_view.private)
    zone_count  = length(oci_dns_zone.internal)
    zone_type   = "PRIMARY"
    view_scope  = "PRIVATE"
    zone_scopes = [for z in oci_dns_zone.internal : z.scope]
  }
  description = "Literal settings exposed for offline architecture tests."
}
