variable "compartment_ocid" {
  type        = string
  description = "Compartment that owns the spoke network."
}

variable "name" {
  type        = string
  description = "Spoke name (used in display names and DNS label)."

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{0,14}$", var.name))
    error_message = "name must be lowercase alphanumeric with dashes, max 15 chars."
  }
}

variable "spoke_cidr" {
  type        = string
  description = "Spoke VCN CIDR block (must not overlap other spokes or the hub)."
}

variable "app_subnet_cidr" {
  type        = string
  description = "App subnet CIDR inside the spoke."
}

variable "freeform_tags" {
  type        = map(string)
  default     = {}
  description = "Freeform tags applied to created resources."
}
