# Sandbox runbook

## Prepare

Run [CI checks](../README.md#run-the-checks) without credentials. Use a fresh private directory and an empty test Organization. Confirm the /20 reservation, budget, quotas, deletion rights and second reviewer.

Keep local state on an encrypted restricted volume. For shared use configure an encrypted remote backend with locking, versioning and tested restore before initialization. Keep secrets, plans and state outside Git and logs.

Inject short-lived SCW_ACCESS_KEY, SCW_SECRET_KEY and SCW_DEFAULT_ORGANIZATION_ID. Match the approved Organization UUID to your credentials and input.

The following procedure is for the default configuration only. For optional access changes read the [lab review criteria](lab.md) first.

## Review

```bash
set -euo pipefail
umask 077
mkdir private
cp examples/paris.tfvars.example private/lab.tfvars
# Replace the zero UUID and confirm your reservation before continuing.
terraform init -lockfile=readonly
terraform plan -input=false -out=private/review.tfplan -var-file=private/lab.tfvars
terraform show -json private/review.tfplan | python3 scripts/check_plan.py
terraform show private/review.tfplan
```

Expect eight creates — one Project, VPC, group and policy, two networks and two ACLs. The script cannot verify unresolved IDs or inherited permissions. Reject unexpected resources, providers, provisioners, replacements, regions or grants. Re-plan after changes.

## Authorized test only

Saved plans execute immediately. After approval run `terraform apply private/review.tfplan`. Record `terraform output -json handover` privately. Verify both ACLs. Require exit 0 from `terraform plan -detailed-exitcode -var-file=private/lab.tfvars` (1 error, 2 changes). Complete [acceptance](acceptance.md).

## Cleanup

Remove test hosts and memberships. Verify state, Organization, Project and inventory. Stop for shared or unmanaged dependencies. Review `terraform plan -destroy -var-file=private/lab.tfvars -out=private/remove.tfplan` and `terraform show private/remove.tfplan`. Only with owner approval run `terraform apply private/remove.tfplan`. Check residual charges and resources. Revoke temporary credentials and retain evidence privately.
