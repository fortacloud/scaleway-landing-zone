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

run "closed_by_default" {
  command = plan
  assert {
    condition     = length(local.network_acls.ipv4.rules) == 0 && local.network_acls.ipv4.default_policy == "drop" && local.network_acls.ipv6.default_policy == "drop" && length(local.reader_apps) == 0
    error_message = "The baseline must keep both tiers closed and have no readers."
  }
}

run "warsaw_postgres" {
  command = plan
  variables {
    name         = "orders"
    region       = "pl-waw"
    network      = "10.80.0.0/20"
    postgres_lab = true
  }
  assert {
    condition     = length(local.postgres_rules) == 2 && local.postgres_rules[0].source_cidr == "10.80.1.10/32" && local.postgres_rules[0].destination_cidr == "10.80.2.10/32" && local.postgres_rules[1].source_cidr == local.db_host && local.postgres_rules[1].destination_cidr == local.app_host && local.network_acls.ipv6.default_policy == "drop" && length(local.reader_apps) == 0
    error_message = "Restrict the exception to the named IPv4 pair."
  }
  assert {
    condition     = alltrue([for r in local.postgres_rules : r.action == "accept" && r.protocol == "TCP"]) && [for r in local.postgres_rules : [r.src_port_low, r.src_port_high, r.dst_port_low, r.dst_port_high]] == [[49152, 65535, 5432, 5432], [5432, 5432, 49152, 65535]]
    error_message = "Check both port ranges and the reverse rule."
  }
}

run "inventory_only" {
  command = plan
  variables { reader_application_id = "66666666-6666-4666-8666-666666666666" }
  assert {
    condition     = one(local.reader_apps) == var.reader_application_id && length(local.postgres_rules) == 0 && one(one(scaleway_iam_policy.read.rule).permission_set_names) == "VPCReadOnly"
    error_message = "Reader enrollment must not change network access."
  }
}

run "reject_placeholder" {
  command = plan
  variables { reader_application_id = "00000000-0000-0000-0000-000000000000" }
  expect_failures = [var.reader_application_id]
}
