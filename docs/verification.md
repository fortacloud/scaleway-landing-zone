# Verification

[Community run 51034521555](https://github.com/fortacloud/scaleway-landing-zone/actions/runs/51034521555) passed on commit `337a600`. [Latest runs](https://github.com/fortacloud/scaleway-landing-zone/actions/workflows/validate.yml)

[CI](../scripts/verify.sh) checks vendor hashes, formatting, eight blueprint cases, four synthetic plan tests, locked initialization and provider validation. The [mock test](../tests/foundation.tftest.hcl) checks subnet ranges, network and ACL counts, and the reader grant.

## Live network test in Warsaw

On 22 December 2026 Forta tested the [VPC module at 194adbb](https://github.com/fortacloud/scaleway-landing-zone/tree/194adbb7c9951997551c979ea429cdae1df59fb1/modules/vendor/vpc) from Community 0.1.0-rc.2. The private lab used Terraform 1.16.5 and Scaleway provider 2.95.0 in an existing test Project in `pl-waw`. The table summarises our observations. The public CI badges above the README track automated checks only.

| Check | Observation |
| --- | --- |
| Before deployment | The API listed zero VPCs and zero Private Networks in the Project in Warsaw. |
| Saved plan | One VPC and two Private Networks. No other changes. |
| After apply | The API matched the Terraform IDs, tags, VPC membership and IPv4 ranges `10.64.1.0/24` and `10.64.2.0/24`. |
| Repeatability | A second plan against the same state returned exit code 0 with no changes. |
| Teardown | Terraform removed the three resources. A separate runner queried the API again and found zero VPCs and zero Private Networks. |

### What this means for an architecture review

A clean second plan shows that Terraform could reconcile this network configuration. It tells us nothing about whether a database will accept a connection from an application. Before relying on isolation, use the [acceptance checklist](acceptance.md) to test allowed and denied flows in both directions, with a known working listener and separate evidence for IPv4 and IPv6.

The [eight-resource preview](lab.md) includes Project creation, IAM and ACLs. Those five additional resources, packet filtering, failure recovery and billing were outside this live test. The networking module comes from the [Scaleway toolkit](../NOTICE). Forta selected the inputs, checked the plan and verified the resulting infrastructure.

## RC2 checks

[Validate sandbox](../.github/workflows/validate.yml) exercises the default and optional inputs, including a [mock Warsaw plan](lab.md). [Community checks](../.github/workflows/security.yml) runs on pushes, pull requests and Tuesdays.

- Gitleaks scans fetched Git history with redaction. Investigate matches privately and rotate exposed keys immediately.
- Trivy scans Terraform configuration with bundled checks. High and critical findings fail CI. Coverage varies by provider. Validate Scaleway-specific behavior with the acceptance checklist.
- Terraform-docs checks the committed reference. Regenerate from the repository root with `terraform-docs markdown table . > docs/terraform.md` using v0.20.0.

Dependabot proposes weekly GitHub Actions and root Terraform dependency updates. Review scanner binaries, checksums, CLI pins and vendored modules manually. No automatic merge or cloud deployment.
