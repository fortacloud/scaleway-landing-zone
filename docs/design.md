# Architecture decisions

## Trust boundaries

The caller supplies a dedicated test Organization. The project is created, never imported. Its identifiers flow into VPC creation and a single IAM rule. The empty group lives at Organization level and gets VPCReadOnly in the new Project. A separately managed identity should handle bootstrap privileges. Do not mix this state with application deployments. Audit inherited grants independently.

Each VPC has two explicitly addressed Private Networks. The provider documents routing and custom route propagation as always on for new VPCs. Upstream exposes deprecated switches, kept true here for compatibility. Transit is disabled. The two ACLs default to drop with no allow rules. These ACLs govern inter-network paths. They cannot establish workload, same-subnet or Internet isolation. Keep all clients detached until the control plane converges. Never attach production traffic to this lab.

## Selection from upstream

| Module | Use | Deliberate limit |
|---|---|---|
| project | Create one Project | No existing project ID and no inline IAM |
| vpc | VPC and two private networks | No upstream inline IAM, security groups or IP reservations |
| vpc-acl | Two family-specific rule sets | Explicit drop overrides upstream accept default |
| iam-group | Empty organization group | No users or applications supplied |

The reader policy is a direct resource to make the grant visible in one place. The generic inline options can widen scope. The pinned VPC module's optional IAM description also uses coalesce with a null fallback, which is invalid if both inputs are null. Leave the unused branch disabled. The upstream bootstrap creates credentials and storage, so its trust and cost boundaries need a separate decision.

Each release must check the upstream commit, license and provider changelog. Compare the four module directories and the lock file. Run tests on a branch, require a clean second plan in an isolated tenant, then regenerate vendor.sha256 after review. Keep copies of state and the previous configuration. A Git rollback alone cannot restore state.

## References
- [Scaleway provider VPC contract](https://github.com/scaleway/terraform-provider-scaleway/blob/v2.95.0/docs/resources/vpc.md)
- [ACL resource](https://github.com/scaleway/terraform-provider-scaleway/blob/v2.95.0/docs/resources/vpc_acl.md)
- [VPC ACL behaviour](https://www.scaleway.com/en/docs/vpc/reference-content/understanding-nacls/)
- [IAM permission sets](https://www.scaleway.com/en/docs/iam/policies-permissions/permission-sets/)
- [Terraform mocks](https://developer.hashicorp.com/terraform/language/tests/mocking)
