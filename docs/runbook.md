# Sandbox runbook

## 1. Before provisioning

Use a fresh private working directory per project and change. Run the entire verification script with no cloud credentials. Stop on failure. Confirm that the test Organization has no production workloads. Validate address ownership across all connected clouds. Reserve the full /20. Obtain budget approval and a second reviewer. Check service quotas and delete permissions.

The sample uses local state. Use an encrypted, access-restricted volume for a short single-operator lab. For a shared run configure an encrypted remote backend with tested locking, versioning and restore before initialising. Do not place backend secrets in files or flags. Inject SCW_ACCESS_KEY, SCW_SECRET_KEY and SCW_DEFAULT_ORGANIZATION_ID using a dedicated, short-lived test identity. Match the Organization UUID to the approved request. Keep credentials, state, plans and client details out of Git and CI artifacts.

## 2. Plan in the protected working directory

```bash
umask 077
mkdir -p private
cp -n examples/paris.tfvars.example private/lab.tfvars
# Edit the copy with the real approved test UUID and reservation.
terraform init -lockfile=readonly
terraform plan -input=false -out=private/review.tfplan -var-file=private/lab.tfvars
set -o pipefail
terraform show -json private/review.tfplan | python3 scripts/check_plan.py
terraform show private/review.tfplan
```

Expect eight creates. Count one Project, VPC, group and policy, two Private Networks and two ACLs. The script is a structural screen. It cannot prove the identity of unresolved IDs, review out-of-band grants or detect every configuration risk. Reject unexpected providers, provisioners, permissions, regions, replacements or unrelated resources. Re-plan after any change. Never log the JSON stream.

## 3. Authorised lab only

After reviewing the saved plan, an authorised operator may run `terraform apply private/review.tfplan`. Saved plans execute immediately. Capture `terraform output -json handover` privately. Check both ACL families, then run `terraform plan -detailed-exitcode -var-file=private/lab.tfvars`. Expect zero. Code two means proposed changes and one means an error. Complete the acceptance record before considering further integration.

## 4. Teardown

Remove any separately created test hosts, memberships and dependencies first. Verify the selected state, account, Project UUID and inventory. Stop if anything is shared. Create and review a destruction plan with `terraform plan -destroy -var-file=private/lab.tfvars -out=private/remove.tfplan` and `terraform show private/remove.tfplan`. Only after explicit owner approval, run `terraform apply private/remove.tfplan`. Never force-delete a Project with unmanaged resources. Check the console for residual resources and charges, revoke temporary credentials and retain evidence according to policy.
