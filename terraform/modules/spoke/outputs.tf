output "vcn_id" {
  value       = oci_core_vcn.spoke.id
  description = "OCID of the spoke VCN."
}

output "app_subnet_id" {
  value       = oci_core_subnet.app.id
  description = "OCID of the app subnet."
}

output "vcn_cidr" {
  value       = var.spoke_cidr
  description = "Spoke VCN CIDR."
}

output "test_surface" {
  value = {
    app_private     = oci_core_subnet.app.prohibit_public_ip_on_vnic
    no_internet_ing = oci_core_subnet.app.prohibit_internet_ingress
    cidr            = var.spoke_cidr
  }
  description = "Literal settings exposed for offline architecture tests."
}
