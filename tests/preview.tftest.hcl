mock_provider "scaleway" {}

run "warsaw_preview" {
  command = plan
  variables {
    organization_id = "11111111-1111-4111-8111-111111111111"
    name            = "orders"
    owner           = "platform-team"
    network         = "10.80.0.0/20"
    region          = "pl-waw"
  }
  assert {
    condition     = output.handover.cidrs.app == "10.80.1.0/24" && output.handover.cidrs.data == "10.80.2.0/24" && output.handover.region == "pl-waw"
    error_message = "Warsaw example changed."
  }
}
