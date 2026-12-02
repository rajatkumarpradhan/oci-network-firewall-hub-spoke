variable "compartment_ocid" {
  type        = string
  description = "Compartment that owns DNS resources."
}

variable "vcn_ids" {
  type        = map(string)
  description = "Map of name => VCN OCID that gets a private view."
}

variable "zones" {
  type        = list(string)
  default     = ["internal.platform.oraclevcn.com"]
  description = "Private zones hosted in each view."
}
