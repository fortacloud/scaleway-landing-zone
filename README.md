# Forta Landing Zone for Scaleway
**Community · sandbox candidate 0.1.0-rc.1** · Terraform 1.16.5 · Scaleway 2.95.0

Review the boundary of one new Scaleway Project before deploying applications. One input selects a /20 reservation. The blueprint derives non-overlapping application and data networks, declares inter-network default drop for both address families and creates an empty, project-scoped network reader group.

**Validation status** — The policy model and synthetic plan checks have local tests. The full provider test and live acceptance are pending. Keep the environment disposable and empty until both pass. This is an independent Forta project.

[Design decisions](docs/design.md) · [Sandbox runbook](docs/runbook.md) · [Acceptance record](docs/acceptance.md) · [Upstream](https://github.com/scaleway/LandingZone/tree/f718c534f16ed220346ea284965bc2ff43af42c5)

![A new Project with an empty reader group, one VPC, two private networks and default drop between tiers](docs/architecture.svg)

## Review without cloud credentials

Run from the root of a clean checkout. Use Linux x86-64, Python 3.11+, Bash and the CLI in .terraform-version. The first three commands need no provider download.

```bash
terraform -chdir=modules/blueprint validate
terraform -chdir=modules/blueprint test
python3 -m unittest discover -s tests
bash scripts/verify.sh
```

The last command also verifies the source manifest, initialises the locked provider, validates the configuration and executes Terraform tests with a mocked provider. GitHub Actions uses the same script. It has read-only repository access, no deployment credentials and no apply step.

## Example request

| Input | Example | Contract |
|---|---|---|
| organization_id | Your test Organization UUID | Mandatory. The all-zero example is rejected. |
| name | claims | Lowercase workload slug, 3–20 characters |
| owner | platform-team | Team slug used for operational tags |
| region | fr-par | fr-par, pl-waw or nl-ams |
| network | 10.64.0.0/20 | Aligned allocation under 10/8, approved by your IPAM owner |

Expected output for the example is ft-claims-sbx with app 10.64.1.0/24 and data 10.64.2.0/24. Remaining space is reserved by convention only. Use separate state and credentials per project. The configuration supplies no routes to Azure, public gateways, workloads, service keys or production access. The group is empty by design. Manual group membership may be reverted by subsequent runs.

## Estimated cost

The [Scaleway VPC FAQ](https://www.scaleway.com/en/docs/vpc/faq/) lists VPCs, routing and ordinary Private Networks as free. The network-only model budgets €0/month for those items. No VM, gateway, load balancer or paid storage is declared. Verify ACL pricing, account plan, taxes and service availability before a real run. External state, logs and temporary acceptance hosts are outside this estimate. A temporary probe pair costs two hourly VM rates times duration plus disks and any connectivity. Remove it after the exercise.

## Why this scope?

The [official toolkit](https://github.com/scaleway/LandingZone) also covers bootstrap, security appliances, backup and interconnection. Here four upstream components are composed into a smaller, reviewable contract. Forta owns the orchestration, naming, address calculation and acceptance process. Check [NOTICE](NOTICE) for provenance. Source is offered under [Apache 2.0](LICENSE).

[Architecture review with Forta](https://forta.cloud/scaleway-consulting/) · [Free self-check](https://forta.cloud/scaleway-landing-zone-assessment/)
