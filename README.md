# Forta Landing Zone for Scaleway

[![Validate sandbox on main](https://github.com/fortacloud/scaleway-landing-zone/actions/workflows/validate.yml/badge.svg?branch=main)](https://github.com/fortacloud/scaleway-landing-zone/actions/workflows/validate.yml)
[![Community checks](https://github.com/fortacloud/scaleway-landing-zone/actions/workflows/security.yml/badge.svg?branch=main)](https://github.com/fortacloud/scaleway-landing-zone/actions/workflows/security.yml)

**Community 0.1.0-rc.2** · Terraform 1.16.5 · Scaleway provider 2.95.0

Can the application subnet reach the database subnet? In this sandbox the intended answer is **no**, even over IPv6. Start with that boundary, verify it in a test Organization, then decide which flows your application actually needs.

The [Paris example](examples/paris.tfvars.example) creates a Project named `ft-claims-sbx` with one VPC. From the `10.64.0.0/20` allocation, Terraform assigns `10.64.1.0/24` to the application tier and `10.64.2.0/24` to the data tier. Two network ACLs default to drop. An empty IAM group gets read access to VPCs in this Project.

**Live-tested on Scaleway · Warsaw, 22 December 2026**

Forta provisioned one VPC and two Private Networks in an existing Project, checked them against the API and ran Terraform again with no changes. After teardown, a separate job found no networks left in the test Project in Warsaw. [Test scope and results](docs/verification.md#live-network-test-in-warsaw) · [Review a workload with Forta](https://forta.cloud/scaleway-consulting/?utm_source=github&utm_medium=referral&utm_campaign=community_warsaw)

[Preview a Warsaw plan](docs/lab.md) · [Review an Azure migration](docs/azure-to-scaleway.md) · [Terraform inputs and outputs](docs/terraform.md)

The [optional labs](docs/lab.md#two-independent-experiments) add a narrow PostgreSQL exception or enroll one inventory application. Both are off by default.

![Project, network boundaries and reader access](docs/architecture.svg)

## When to use Forta or the Scaleway toolkit

| Decision | [Scaleway Landing Zone Toolkit](https://github.com/scaleway/LandingZone/tree/f718c534f16ed220346ea284965bc2ff43af42c5) | Forta Community |
| --- | --- | --- |
| Starting point | Choose individual modules or deploy the staged reference architecture | Bring a test Organization and one approved /20 |
| Networking | The reference design connects spokes through a hub with shared egress and VPN | One VPC, two Private Networks, no gateway or VPN |
| Operations | Bootstrap and project factory stages are available | You manage credentials, state and one Project per deployment |

Use the upstream architecture if you need central inspection or hybrid connectivity. For a single segmentation test, Forta combines [four upstream modules](NOTICE) with fixed subnet calculations, a Project reader policy and plan checks.

## Run the checks

On Linux x86-64 with Bash, Python 3.11+ and Terraform installed, use a clean checkout without cloud credentials.

```bash
bash scripts/verify.sh
```

CI downloads the provider and tests the configuration with simulated resources. **Live traffic and effective permissions remain unverified.** Budget for temporary hosts and storage before testing in Scaleway.

[Design decisions](docs/design.md) · [Verification](docs/verification.md) · [Sandbox runbook](docs/runbook.md) · [Acceptance checklist](docs/acceptance.md)

[Discuss your architecture with Forta](https://forta.cloud/scaleway-consulting/) · [Landing zone self-check](https://forta.cloud/scaleway-landing-zone-assessment/)
