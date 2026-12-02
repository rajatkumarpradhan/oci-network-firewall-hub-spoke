variable "compartment_ocid" {
  type        = string
  description = "Compartment that owns the DRG."
}

variable "vcn_ids" {
  type        = map(string)
  description = "Map of name => VCN OCID to attach (hub and spokes)."
}
