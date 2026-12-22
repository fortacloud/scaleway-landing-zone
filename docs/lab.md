# Warsaw lab

## Preview the plan without an account

In a fresh checkout with Terraform 1.16.5 and no cloud credentials, run the following. Internet access is needed for provider installation.

```bash
terraform init -backend=false -lockfile=readonly
terraform test -filter=tests/preview.tftest.hcl -verbose
```

[Mock provider](https://developer.hashicorp.com/terraform/language/tests/mocking) preview for [orders in pl-waw](../examples/warsaw.tfvars.example). This illustrative first plan assumes an empty state. All IDs are simulated or unknown. The zero UUID in example files deliberately fails validation until replaced. The test supplies a dummy UUID internally.

```text
+ module.project.scaleway_account_project.this                  ft-orders-sbx
+ module.network.scaleway_vpc.this                            pl-waw
+ module.network.scaleway_vpc_private_network.networks["app"]  10.80.1.0/24
+ module.network.scaleway_vpc_private_network.networks["data"] 10.80.2.0/24
+ module.boundary.scaleway_vpc_acl.this["ipv4"]                drop
+ module.boundary.scaleway_vpc_acl.this["ipv6"]                drop
+ module.readers.scaleway_iam_group.this                      empty
+ scaleway_iam_policy.read                                    VPCReadOnly

Plan: 8 to add, 0 to change, 0 to destroy.
```

## Two independent experiments

Keep the [baseline](runbook.md) closed until its acceptance checks pass. Use a disposable test Organization. The baseline plan checker intentionally rejects exceptions, membership changes and in-place updates. Keep that gate intact. For either experiment obtain separate approval and review a new saved plan manually against the exact changes below. Stop on any unrelated diff.

### PostgreSQL

[Optional input](../examples/postgres.tfvars.example) sets `postgres_lab = true`. Reserve and independently verify both host addresses first. No compute, IP reservations or database are created. Only the IPv4 ACL should gain two TCP rules.

| From | To | Ports |
| --- | --- | --- |
| 10.80.1.10/32 | 10.80.2.10/32 | 49152–65535 → 5432 |
| 10.80.2.10/32 | 10.80.1.10/32 | 5432 → 49152–65535 |

[Stateless ACLs](https://www.scaleway.com/en/docs/vpc/reference-content/understanding-nacls/) also permit unsolicited reverse packets matching that tuple. Use stateful host controls. Confirm the client's actual source range. A client using 40000 will fail by design. IPv6 stays closed.

With approved temporary hosts, verify listeners locally. Test a connection from client port 55000 to 5432 before and after the exception. Expect only the second to succeed. Confirm port 5433 and a second client stay blocked. Check packet evidence at both ends. Remove the exception and repeat before releasing either IP.

### IAM inventory

Set `reader_application_id` privately to one existing test application's UUID. Verify its Organization, owner and existing grants first. Only the reader group's application membership should change. No user, key or new policy is created. Terraform owns this group's membership.

With the inventory identity, verify VPC reads in this Project, a denied test change and denied reads of an unrelated test Project. Unexpected access warrants an inherited-grant review. Return the input to null, verify removal and repeat the access check. Revoke test credentials and follow [cleanup](runbook.md#cleanup).
