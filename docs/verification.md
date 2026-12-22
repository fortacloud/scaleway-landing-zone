# Verification

[Community run 51034521555](https://github.com/fortacloud/scaleway-landing-zone/actions/runs/51034521555) passed on commit `337a600`. [Latest runs](https://github.com/fortacloud/scaleway-landing-zone/actions/workflows/validate.yml)

[CI](../scripts/verify.sh) checks vendor hashes, formatting, eight blueprint cases, four synthetic plan tests, locked initialization and provider validation. The [mock test](../tests/foundation.tftest.hcl) checks subnet ranges, network and ACL counts, and the reader grant.

The [acceptance checklist](acceptance.md) covers live API behavior, access, traffic, recovery and cost. No live run is recorded.
