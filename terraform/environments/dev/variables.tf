variable "region" {
  type        = string
  default     = "ap-hyderabad-1"
  description = "OCI region for the provider."
}

variable "compartment_ocid" {
  type        = string
  description = "Compartment that owns every resource in this stack. Pass via TF_VAR_compartment_ocid; never commit."
}

variable "alarm_topic_ocid" {
  type        = string
  description = "ONS topic OCID for network alarms. Pass via TF_VAR_alarm_topic_ocid; never commit."
}

variable "spoke_a_cidr" {
  type        = string
  default     = "10.31.0.0/16"
  description = "Spoke A VCN CIDR."
}

variable "spoke_b_cidr" {
  type        = string
  default     = "10.32.0.0/16"
  description = "Spoke B VCN CIDR."
}

variable "name_prefix" {
  type        = string
  default     = "hubspoke"
  description = "Prefix for display names."
}

variable "freeform_tags" {
  type = map(string)
  default = {
    project     = "oci-network-firewall-hub-spoke"
    environment = "dev"
  }
  description = "Freeform tags applied to created resources."
}
