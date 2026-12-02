# oci-network-firewall-hub-spoke

Hub-and-spoke network segmentation on Oracle Cloud Infrastructure: two spoke
VCNs attached to a hub VCN through a **Dynamic Routing Gateway (DRG)**, an
**OCI Network Firewall** (with an inspection policy) in the hub examining
east-west traffic, **private DNS** resolver views per spoke, VCN **flow
logs**, and a **Monitoring** alarm on firewall health. All expressed as
tested Terraform modules plus a unit-tested Python firewall-policy auditor.

## Deployment status (read this first)

**Nothing in this repo has been applied to a live OCI tenancy.** What has
actually run, in CI and locally:

- `terraform fmt -check`, `terraform init -backend=false`, `terraform validate` against the real OCI provider schema
- `terraform test` with a **mocked** OCI provider (8 runs, offline, no cloud calls)
- Python unit tests for the policy auditor (offline, no cloud calls)

It has **not** been deployed, and no screenshots here show a live OCI console
session. The Terraform is written to be apply-ready for a real tenancy
(variables, no hard-coded OCIDs), but applying it would create real, billed
resources and needs the owner's approval and credentials first.

## Architecture

```
spoke-a VCN ─┐                    ┌─ hub VCN ── OCI Network Firewall
             ├─ DRG (hub-spoke) ──┤    (inspection policy: deny-by-default)
spoke-b VCN ─┘                    └─ flow logs, private DNS, alarm
```

- `terraform/modules/hub` - hub VCN, firewall subnet, NSG
- `terraform/modules/spoke` - reusable spoke VCN, app subnet, NSG (no public IPs)
- `terraform/modules/drg` - DRG plus VCN attachments routing spoke traffic to the hub
- `terraform/modules/firewall` - OCI Network Firewall + policy (deny-by-default, allowlisted apps)
- `terraform/modules/dns` - private DNS resolver and per-spoke views
- `terraform/modules/observability` - flow logs + alarm on firewall health
- `terraform/environments/dev` - composition root wiring hub, two spokes, DRG, firewall, DNS, observability
- `fn/audit/policy_auditor.py` - dependency-free auditor for firewall policy rule sets

## What is real vs simulated

| Piece | Status |
| --- | --- |
| Terraform modules, environment, CI workflow | Real code, validated and tested offline |
| `terraform test` results | Real runs against a mocked provider |
| Python policy auditor + tests | Real code, real executed tests |
| Any live VCN, DRG, firewall or alarm | **Not created** - requires tenancy + approval |

## Local checks

```
terraform -chdir=terraform/environments/dev init -backend=false
terraform -chdir=terraform/environments/dev validate
terraform -chdir=terraform/environments/dev test
python -m unittest discover -s tests -v
```

CI runs the same four commands on every push (see `.github/workflows/ci.yml`).
