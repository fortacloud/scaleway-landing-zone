# Design decisions

### Why reserve a /20 for two /24s?

[The blueprint](../modules/blueprint/main.tf) fixes subnet indexes 1 and 2. Adding a third tier at index 3 preserves both addresses. The trade-off is fourteen unused /24s. Terraform checks alignment within 10/8. Your IPAM must reserve the block and catch overlaps with Azure or on-premises routes.

### Why keep routing enabled?

[New VPCs](https://github.com/scaleway/terraform-provider-scaleway/blob/v2.95.0/docs/resources/vpc.md) have routing and custom route propagation enabled. Transit stays off. The [upstream ACL module](../modules/vendor/vpc-acl/variables.tf) defaults to accept, so we explicitly drop both families. Verify [inter-network filtering](https://www.scaleway.com/en/docs/vpc/reference-content/understanding-nacls/) before attaching workloads. Same-subnet traffic and internet exposure require separate controls.

### Why an empty group?

[One explicit policy](../main.tf) grants VPCReadOnly in the new Project. The group belongs to the Organization. Check inherited grants independently. Terraform may revert manual membership changes.

### Upgrades

Review [upstream](../NOTICE), provider changes and lockfile before refreshing vendor.sha256. Test on a branch and require a clean second plan. Retain the previous code and a restorable state snapshot.
