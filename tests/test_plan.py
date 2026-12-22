import unittest
from scripts.check_plan import inspect, EXPECTED

def fixture():
    rows=[]
    for kind,n in EXPECTED.items():
        for i in range(n):
            values={"default_policy":"drop","is_ipv6":bool(i),"enable_transitivity":False,
                    "rule":[{"permission_set_names":["VPCReadOnly"],"project_ids":[None]}]}
            rows.append({"mode":"managed","type":kind,"change":{"actions":["create"],"after":values,"after_unknown":{"group_id": True}}})
    return {"format_version":"1.2","resource_changes":rows}

class Plan(unittest.TestCase):
    def test_inventory(self):
        self.assertEqual(inspect(fixture())["result"],"review-required")
    def test_holds(self):
        for kind, field, value in [
          ("scaleway_vpc","enable_transitivity",True),("scaleway_vpc_acl","default_policy","accept"),
          ("scaleway_vpc_acl","rules",[{}]),("scaleway_vpc_acl","is_ipv6",True),
          ("scaleway_iam_group","user_ids",["member"]),("scaleway_iam_policy","rule",[]),
          ("scaleway_iam_policy","rule",[{"permission_set_names":["VPCFullAccess"],"project_ids":["x"]}])]:
            with self.subTest(field=field):
                p=fixture()
                next(r for r in p["resource_changes"] if r["type"]==kind)["change"]["after"][field]=value
                with self.assertRaises(ValueError): inspect(p)
    def test_delete(self):
        p=fixture()
        p["resource_changes"][0]["change"]["actions"]=["delete","create"]
        with self.assertRaises(ValueError): inspect(p)
    def test_partial(self):
        p=fixture()
        p["resource_changes"].pop()
        with self.assertRaises(ValueError): inspect(p)
