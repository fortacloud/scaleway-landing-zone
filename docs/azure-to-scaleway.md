# Moving one Azure application to Scaleway

Consider an internal order service with a PostgreSQL database. Before copying any data, decide which identities need access, which connections must survive and what would trigger a rollback. Use synthetic orders in the sandbox.

| Azure starting point | Scaleway design question | Evidence before cutover |
| --- | --- | --- |
| Management groups and subscriptions | Which Organization owns the Projects? Rebuild the scope map and identify shared services. | Named owners, billing boundary and inherited access review |
| Microsoft Entra ID and Azure RBAC | Which people and applications need IAM groups and policies? A VPC reader cannot replace every Azure Reader use case. | Test an allowed read and a denied change using each identity |
| VNet and subnets | Which prefixes can the VPC and Private Networks use without colliding with existing routes? | IPAM allocation, DNS resolution and route review |
| Network security groups | Stateful Azure rules need redesign for stateless inter-network ACLs. Account for both directions and host firewalls. | [Connection tests](lab.md) with a positive control |
| Azure Policy | Which requirements can be checked in Terraform? Who catches console changes? | Negative test per control and a named reviewer for drift |
| Azure Monitor | Which telemetry is available in Cockpit? Check retention, export, alert coverage and regional availability. | Deliver a test alert and retrieve a dated event |

## A practical go/no-go decision

1. Inventory callers, private DNS zones, secrets, database extensions, backup requirements and Azure dependencies. Agree maximum data loss, downtime and rollback thresholds.
2. Run the [Warsaw preview](lab.md). Reject overlap with connected networks. Keep Azure authoritative while testing synthetic requests in isolation.
3. Before any migration, rehearse restore into a separate database. Measure latency and restore time. Compare order counts and totals after replaying identical requests.
4. Schedule a write freeze for cutover. Reconcile the final delta before routing clients. If validation fails before writes resume, restore the original route. Once the target accepts writes, reconcile those writes before switching back.

Community provisions the network and reader boundary only. Database migration, identity federation, connectivity, DNS, logging and recovery are separate workstreams.

[Azure NSGs](https://learn.microsoft.com/en-us/azure/virtual-network/network-security-groups-overview) · [Azure RBAC scope](https://learn.microsoft.com/en-us/azure/role-based-access-control/scope-overview) · [Scaleway IAM](https://www.scaleway.com/en/docs/iam/policies-permissions/permission-sets/) · [Scaleway ACLs](https://www.scaleway.com/en/docs/vpc/reference-content/understanding-nacls/) · [Cockpit](https://www.scaleway.com/en/docs/observability/cockpit/)

[Discuss a landing zone review with Forta](https://forta.cloud/scaleway-consulting/)
