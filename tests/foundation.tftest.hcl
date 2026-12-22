mock_provider "scaleway" {
  mock_resource "scaleway_account_project" {
    defaults = { id = "22222222-2222-4222-8222-222222222222" }
  }
  mock_resource "scaleway_iam_group" {
    defaults = { id = "33333333-3333-4333-8333-333333333333" }
  }
  mock_resource "scaleway_vpc" {
    defaults = { id = "fr-par/44444444-4444-4444-8444-444444444444" }
  }
}
variables {
  organization_id = "11111111-1111-4111-8111-111111111111"
  name            = "claims"
  owner           = "platform-team"
  network         = "10.64.0.0/20"
}
run "sandbox" {
  command = apply
  assert {
    condition     = output.handover.cidrs.app == "10.64.1.0/24" && output.handover.cidrs.data == "10.64.2.0/24" && length(output.handover.network_ids) == 2 && length(output.handover.acl_ids) == 2
    error_message = "Unexpected subnet or ACL inventory."
  }
  assert {
    condition     = length(one(scaleway_iam_policy.read.rule).project_ids) == 1 && one(one(scaleway_iam_policy.read.rule).permission_set_names) == "VPCReadOnly" && one(one(scaleway_iam_policy.read.rule).project_ids) == module.project.id
    error_message = "Reader grant widened."
  }
}
