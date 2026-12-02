import json
import unittest

from fn.audit.policy_auditor import (
    audit_rules,
    handle,
    normalize_rule,
    verdict,
)

ALLOW = {
    "name": "allow-apps",
    "action": "ALLOW",
    "sources": ["10.31.0.0/16", "10.32.0.0/16"],
    "destinations": ["10.31.0.0/16", "10.32.0.0/16"],
    "ports": [443, 1522],
}
DENY_ALL = {
    "name": "deny-all",
    "action": "DROP",
    "sources": ["0.0.0.0/0"],
    "destinations": ["0.0.0.0/0"],
}


class TestNormalize(unittest.TestCase):
    def test_good_rule(self):
        rule = normalize_rule(dict(ALLOW))
        self.assertEqual(rule["action"], "ALLOW")
        self.assertEqual(rule["ports"], [443, 1522])

    def test_missing_field_rejected(self):
        with self.assertRaises(ValueError):
            normalize_rule({"action": "ALLOW"})

    def test_non_dict_rejected(self):
        with self.assertRaises(ValueError):
            normalize_rule(["allow-apps"])

    def test_unknown_action_rejected(self):
        with self.assertRaises(ValueError):
            normalize_rule({"name": "x", "action": "PERMIT"})

    def test_empty_name_rejected(self):
        with self.assertRaises(ValueError):
            normalize_rule({"name": "", "action": "ALLOW"})

    def test_bad_port_rejected(self):
        with self.assertRaises(ValueError):
            normalize_rule({"name": "x", "action": "ALLOW", "ports": [0]})
        with self.assertRaises(ValueError):
            normalize_rule({"name": "x", "action": "ALLOW", "ports": [70000]})
        with self.assertRaises(ValueError):
            normalize_rule({"name": "x", "action": "ALLOW", "ports": [True]})

    def test_ports_deduped_and_sorted(self):
        rule = normalize_rule({"name": "x", "action": "ALLOW", "ports": [1522, 443, 443]})
        self.assertEqual(rule["ports"], [443, 1522])


class TestAudit(unittest.TestCase):
    def test_clean_policy_passes(self):
        rules = [normalize_rule(dict(ALLOW)), normalize_rule(dict(DENY_ALL))]
        self.assertEqual(audit_rules(rules), [])

    def test_empty_policy_flagged(self):
        self.assertTrue(audit_rules([]))

    def test_missing_deny_by_default(self):
        rules = [normalize_rule(dict(ALLOW))]
        findings = audit_rules(rules)
        self.assertTrue(any("deny-by-default" in f for f in findings))

    def test_unrestricted_allow_flagged(self):
        bad = normalize_rule({
            "name": "open",
            "action": "ALLOW",
            "sources": ["0.0.0.0/0"],
            "destinations": ["0.0.0.0/0"],
            "ports": [443],
        })
        rules = [bad, normalize_rule(dict(DENY_ALL))]
        findings = audit_rules(rules)
        self.assertTrue(any("unrestricted" in f for f in findings))

    def test_all_ports_allow_flagged(self):
        bad = normalize_rule({
            "name": "wide",
            "action": "ALLOW",
            "sources": ["10.31.0.0/16"],
            "destinations": ["10.32.0.0/16"],
        })
        rules = [bad, normalize_rule(dict(DENY_ALL))]
        findings = audit_rules(rules)
        self.assertTrue(any("all ports" in f for f in findings))

    def test_verdict(self):
        self.assertEqual(verdict([]), "pass")
        self.assertEqual(verdict(["x"]), "fail")


class TestHandle(unittest.TestCase):
    def test_handle_good(self):
        out = handle(json.dumps([ALLOW, DENY_ALL]))
        self.assertTrue(out["ok"])
        self.assertEqual(out["verdict"], "pass")
        self.assertEqual(out["rule_count"], 2)

    def test_handle_flags_bad_policy(self):
        out = handle(json.dumps([ALLOW]))
        self.assertTrue(out["ok"])
        self.assertEqual(out["verdict"], "fail")

    def test_handle_invalid_json(self):
        self.assertFalse(handle("[oops")["ok"])

    def test_handle_non_array(self):
        out = handle(json.dumps({"name": "x"}))
        self.assertFalse(out["ok"])
        self.assertIn("array", out["error"])

    def test_handle_bad_rule(self):
        out = handle(json.dumps([{"action": "ALLOW"}]))
        self.assertFalse(out["ok"])
        self.assertIn("missing fields", out["error"])


if __name__ == "__main__":
    unittest.main()
