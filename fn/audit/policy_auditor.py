"""Firewall policy auditor (dependency-free).

Validates an OCI network firewall policy rule set (as exported JSON), checks
it against segmentation guardrails (deny-by-default present, no unrestricted
allow, port scoping), and formats findings. Runs offline: no OCI SDK, so unit
tests need no cloud access.
"""

import json
import sys

VALID_ACTIONS = ("ALLOW", "DROP", "REJECT", "INSPECT")
UNRESTRICTED = "0.0.0.0/0"
REQUIRED_RULE_FIELDS = ("name", "action")


def normalize_rule(rule):
    """Validate one security rule and return a normalized dict."""
    if not isinstance(rule, dict):
        raise ValueError("rule must be a JSON object")
    missing = [f for f in REQUIRED_RULE_FIELDS if f not in rule]
    if missing:
        raise ValueError("missing fields: %s" % ", ".join(missing))
    action = rule["action"]
    if action not in VALID_ACTIONS:
        raise ValueError("unknown action: %r" % (action,))
    ports = rule.get("ports", [])
    if not isinstance(ports, list):
        raise ValueError("ports must be a list")
    for p in ports:
        if not isinstance(p, int) or isinstance(p, bool) or p < 1 or p > 65535:
            raise ValueError("invalid port: %r" % (p,))
    name = str(rule["name"])
    if not name:
        raise ValueError("rule name cannot be empty")
    return {
        "name": name,
        "action": action,
        "sources": [str(s) for s in rule.get("sources", [])],
        "destinations": [str(d) for d in rule.get("destinations", [])],
        "ports": sorted(set(ports)),
    }


def audit_rules(rules):
    """Audit normalized rules and return a list of findings (strings)."""
    findings = []
    if not rules:
        findings.append("policy has no rules; nothing is enforced")
        return findings
    last = rules[-1]
    if not (
        last["action"] in ("DROP", "REJECT")
        and UNRESTRICTED in last["sources"]
        and UNRESTRICTED in last["destinations"]
    ):
        findings.append("policy is not deny-by-default: last rule must drop 0.0.0.0/0 -> 0.0.0.0/0")
    for rule in rules[:-1]:
        if rule["action"] == "ALLOW":
            if UNRESTRICTED in rule["sources"] and UNRESTRICTED in rule["destinations"]:
                findings.append("rule %r allows unrestricted traffic" % rule["name"])
            if not rule["ports"]:
                findings.append("rule %r allows traffic on all ports" % rule["name"])
    allow_count = sum(1 for r in rules if r["action"] == "ALLOW")
    if allow_count > 10:
        findings.append("policy has %d allow rules; consider consolidating" % allow_count)
    return findings


def verdict(findings):
    """Overall verdict from findings."""
    return "pass" if not findings else "fail"


def handle(raw):
    """Entry point: raw JSON array of rules -> result dict."""
    try:
        payload = json.loads(raw)
    except (TypeError, ValueError):
        return {"ok": False, "error": "invalid JSON"}
    if not isinstance(payload, list):
        return {"ok": False, "error": "payload must be a JSON array"}
    try:
        rules = [normalize_rule(r) for r in payload]
    except ValueError as exc:
        return {"ok": False, "error": str(exc)}
    findings = audit_rules(rules)
    return {
        "ok": True,
        "rule_count": len(rules),
        "verdict": verdict(findings),
        "findings": findings,
    }


if __name__ == "__main__":
    data = sys.stdin.read()
    print(json.dumps(handle(data), indent=2, sort_keys=True))
