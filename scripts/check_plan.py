"""Read terraform show -json on stdin. Never write sensitive payloads."""
import collections
import json
import sys

EXPECTED = collections.Counter({
    "scaleway_account_project": 1, "scaleway_vpc": 1,
    "scaleway_vpc_private_network": 2, "scaleway_vpc_acl": 2,
    "scaleway_iam_group": 1, "scaleway_iam_policy": 1,
})

def inspect(plan):
    if (str(plan.get("format_version","")).split(".")[0] != "1"
            or plan.get("errored") or plan.get("complete") is False
            or plan.get("deferred_changes") or plan.get("resource_drift")):
        raise ValueError("Invalid, incomplete or drifted plan")
    resources = [r for r in plan["resource_changes"] if r["mode"] == "managed"]
    if collections.Counter(r["type"] for r in resources) != EXPECTED:
        raise ValueError("Unexpected resource inventory")
    families = []
    for r in resources:
        c = r["change"]
        if c["actions"] not in (["create"], ["no-op"]) or c.get("importing"):
            raise ValueError("Review updates, imports and deletions manually")
        v = c["after"]
        u = c.get("after_unknown") or {}
        kind = r["type"]
        if kind == "scaleway_vpc_acl":
            if v.get("default_policy") != "drop" or v.get("rules") or u.get("rules"):
                raise ValueError("ACL must drop with no exceptions")
            families.append(v["is_ipv6"])
        if kind == "scaleway_vpc" and v.get("enable_transitivity") is not False:
            raise ValueError("Unexpected transit")
        if kind == "scaleway_iam_group" and any(v.get(k) or u.get(k) for k in ("user_ids","application_ids")):
            raise ValueError("Reader group must start empty")
        if kind == "scaleway_iam_policy":
            rules = v["rule"]
            if (len(rules)!=1 or rules[0].get("permission_set_names")!=["VPCReadOnly"]
                    or rules[0].get("organization_id") or v.get("user_id")
                    or v.get("application_id") or v.get("no_principal")):
                raise ValueError("Unexpected IAM scope or grant")
            if len(rules[0].get("project_ids") or [])!=1:
                raise ValueError("Expected one project binding")
            if not (v.get("group_id") or u.get("group_id")):
                raise ValueError("Missing group binding")
    if set(families)!={True,False}:
        raise ValueError("Both address families required")
    return {"inventory":dict(EXPECTED),"result":"review-required",
            "checks_pending":["target Organization and Project","group UUID","inherited access","effective network isolation"]}

if __name__=="__main__":
    try:
        print(json.dumps(inspect(json.load(sys.stdin)),indent=2))
    except (ValueError,TypeError,KeyError,AttributeError,IndexError):
        sys.exit("Hold deployment. Check inventory, actions, IAM and both ACLs in a protected plan review.")
