variable "compartment_ocid" {
  type        = string
  description = "Compartment that owns the firewall and policy."
}

variable "name_prefix" {
  type        = string
  description = "Prefix for display names."
}

variable "firewall_subnet_id" {
  type        = string
  description = "Hub firewall subnet OCID that hosts the firewall VNIC."
}

variable "spoke_cidrs" {
  type        = list(string)
  description = "Spoke VCN CIDRs the inspection policy references."
}

variable "allowed_app_ports" {
  type        = list(number)
  default     = [443, 1522]
  description = "Destination ports allowed between spokes (HTTPS and SQL*Net)."

  validation {
    condition     = alltrue([for p in var.allowed_app_ports : p > 0 && p <= 65535])
    error_message = "ports must be valid TCP/UDP ports."
  }
}

variable "freeform_tags" {
  type        = map(string)
  default     = {}
  description = "Freeform tags applied to created resources."
}
