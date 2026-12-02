variable "compartment_ocid" {
  type        = string
  description = "Compartment that owns the hub network."
}

variable "hub_cidr" {
  type        = string
  default     = "10.30.0.0/16"
  description = "Hub VCN CIDR block."
}

variable "firewall_subnet_cidr" {
  type        = string
  default     = "10.30.1.0/24"
  description = "Subnet CIDR for the network firewall."
}

variable "freeform_tags" {
  type        = map(string)
  default     = {}
  description = "Freeform tags applied to created resources."
}
