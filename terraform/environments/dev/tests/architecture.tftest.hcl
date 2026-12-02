# Architecture tests. The OCI provider is MOCKED: no tenancy, no credentials,
# no live resources. Plan runs verify literal settings via module test
# surfaces; an apply run against the mock verifies cross-resource wiring.

mock_provider "oci" {}

variables {
  compartment_ocid = "ocid1.compartment.oc1..tftest"
  alarm_topic_ocid = "ocid1.onstopic.oc1..tftest"
  spoke_a_cidr     = "10.31.0.0/16"
  spoke_b_cidr     = "10.32.0.0/16"
}

run "hub_firewall_subnet_private" {
  command = plan

  assert {
    condition     = module.hub.test_surface.subnet_private && module.hub.test_surface.no_internet_ing
    error_message = "firewall subnet must be private with no internet ingress"
  }

  assert {
    condition     = module.hub.test_surface.ingress_protocol == "all"
    error_message = "hub NSG must allow hub-internal traffic to the firewall"
  }
}

run "spokes_private_and_distinct" {
  command = plan

  assert {
    condition     = module.spoke_a.test_surface.app_private && module.spoke_b.test_surface.app_private
    error_message = "spoke app subnets must prohibit public IPs"
  }

  assert {
    condition     = module.spoke_a.test_surface.no_internet_ing && module.spoke_b.test_surface.no_internet_ing
    error_message = "spoke app subnets must block internet ingress"
  }

  assert {
    condition     = module.spoke_a.test_surface.cidr != module.spoke_b.test_surface.cidr
    error_message = "spoke CIDRs must not overlap"
  }
}

run "drg_attaches_all_vcns" {
  command = plan

  assert {
    condition     = module.drg.test_surface.attachment_count == 3
    error_message = "DRG must attach the hub and both spokes"
  }

  assert {
    condition     = alltrue([for t in module.drg.test_surface.attachment_types : t == "VCN"])
    error_message = "all DRG attachments must be VCN attachments"
  }
}

run "firewall_deny_by_default" {
  command = plan

  assert {
    condition     = module.firewall.test_surface.allow_rule_action == "ALLOW"
    error_message = "policy must contain an allow rule for spoke app traffic"
  }

  assert {
    condition     = module.firewall.test_surface.deny_all_last == true
    error_message = "policy must end with a drop-everything rule"
  }
}

run "dns_private_views_per_spoke" {
  command = plan

  assert {
    condition     = module.dns.test_surface.view_count == 2 && module.dns.test_surface.zone_count == 2
    error_message = "each spoke VCN must get a private view and zone"
  }

  assert {
    condition     = module.dns.test_surface.view_scope == "PRIVATE"
    error_message = "DNS views must be private scope"
  }

  assert {
    condition     = module.dns.test_surface.zone_type == "PRIMARY"
    error_message = "internal zones must be primary"
  }
}

run "flow_logs_and_alarm" {
  command = plan

  assert {
    condition     = module.observability.test_surface.flow_log_count == 3
    error_message = "flow logs must cover the hub and both spokes"
  }

  assert {
    condition     = module.observability.test_surface.flow_log_type == "SERVICE"
    error_message = "flow logs must be service logs"
  }

  assert {
    condition     = module.observability.test_surface.alarm_enabled == true
    error_message = "firewall alarm must be enabled"
  }

  assert {
    condition     = module.observability.test_surface.alarm_namespace == "oci_network_firewall"
    error_message = "alarm must target the network firewall metric namespace"
  }
}

run "wiring_apply" {
  command = apply

  assert {
    condition     = module.firewall.test_surface.fw_policy == module.firewall.test_surface.policy_id
    error_message = "firewall must use the hub inspection policy"
  }

  assert {
    condition     = contains(module.observability.test_surface.destinations, "ocid1.onstopic.oc1..tftest")
    error_message = "alarm must notify the configured topic"
  }
}
