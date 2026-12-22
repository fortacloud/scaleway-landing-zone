variables {
  organization_id = "11111111-1111-4111-8111-111111111111"
  name            = "claims"
  owner           = "platform-team"
  network         = "10.64.0.0/20"
}
run "paris" {
  command = plan
  assert {
    condition     = output.networks.app.ipv4_subnet_cidr == "10.64.1.0/24" && output.networks.data.ipv4_subnet_cidr == "10.64.2.0/24" && output.prefix == "ft-claims-sbx"
    error_message = "Address or name mismatch"
  }
  assert {
    condition     = output.acls.ipv4.default_policy == "drop" && output.acls.ipv6.default_policy == "drop" && !output.acls.ipv4.is_ipv6 && output.acls.ipv6.is_ipv6 && contains(output.tags, "owner=platform-team")
    error_message = "Isolation or tagging regression"
  }
}
run "warsaw" {
  command = plan
  variables {
    network = "10.255.240.0/20"
    region  = "pl-waw"
  }
  assert {
    condition     = output.networks.data.ipv4_subnet_cidr == "10.255.242.0/24"
    error_message = "Boundary regression"
  }
}
run "misaligned" {
  command = plan
  variables { network = "10.0.1.0/20" }
  expect_failures = [var.network]
}
run "outside" {
  command = plan
  variables { network = "172.16.0.0/20" }
  expect_failures = [var.network]
}
run "unsupported" {
  command = plan
  variables { region = "us-west" }
  expect_failures = [var.region]
}
run "production" {
  command = plan
  variables { name = "claims-prod" }
  expect_failures = [var.name]
}
run "email" {
  command = plan
  variables { owner = "person@example.org" }
  expect_failures = [var.owner]
}
run "placeholder" {
  command = plan
  variables { organization_id = "00000000-0000-0000-0000-000000000000" }
  expect_failures = [var.organization_id]
}
