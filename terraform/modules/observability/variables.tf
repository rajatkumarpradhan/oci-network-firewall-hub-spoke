variable "compartment_ocid" {
  type        = string
  description = "Compartment that owns monitoring resources."
}

variable "vcn_ids" {
  type        = map(string)
  description = "Map of name => VCN OCID to flow-log."
}

variable "firewall_id" {
  type        = string
  description = "OCID of the network firewall to alarm on."
}

variable "alarm_topic_id" {
  type        = string
  description = "ONS topic OCID that receives alarm notifications."
}

variable "is_enabled" {
  type        = bool
  default     = true
  description = "Whether the alarm is enabled."
}
