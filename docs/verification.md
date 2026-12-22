# Verification

[Community run 51034521555](https://github.com/fortacloud/scaleway-landing-zone/actions/runs/51034521555) passed on commit `337a600`. [Latest runs](https://github.com/fortacloud/scaleway-landing-zone/actions/workflows/validate.yml)

[CI](../scripts/verify.sh) checks vendor hashes, formatting, eight blueprint cases, four synthetic plan tests, locked initialization and provider validation. The [mock test](../tests/foundation.tftest.hcl) checks subnet ranges, network and ACL counts, and the reader grant.

The [acceptance checklist](acceptance.md) covers live API behavior, access, traffic, recovery and cost. No live run is recorded.

## RC2 checks

[Validate sandbox](../.github/workflows/validate.yml) exercises the default and optional inputs, including a [mock Warsaw plan](lab.md). [Community checks](../.github/workflows/security.yml) runs on pushes, pull requests and Tuesdays.

- Gitleaks scans fetched Git history with redaction. Investigate matches privately and rotate exposed keys immediately.
- Trivy scans Terraform configuration with bundled checks. High and critical findings fail CI. Coverage varies by provider. Validate Scaleway-specific behavior with the acceptance checklist.
- Terraform-docs checks the committed reference. Regenerate from the repository root with `terraform-docs markdown table . > docs/terraform.md` using v0.20.0.

Dependabot proposes weekly GitHub Actions and root Terraform dependency updates. Review scanner binaries, checksums, CLI pins and vendored modules manually. No automatic merge or cloud deployment.
