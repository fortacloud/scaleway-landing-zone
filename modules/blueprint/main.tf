variable "organization_id" {
  type        = string
  nullable    = false
  description = "Explicit target Organization UUID. Use a dedicated test organization."
  validation {
    condition     = can(regex("^[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}$", var.organization_id)) && var.organization_id != "00000000-0000-0000-0000-000000000000"
    error_message = "Supply a nonzero lowercase organization UUID."
  }
}
variable "name" {
  type        = string
  nullable    = false
  description = "Workload slug without environment suffix."
  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,18}[a-z0-9]$", var.name)) && !can(regex("(^|-)(prod|production)(-|$)", var.name))
    error_message = "Use 3 to 20 lower-case DNS characters for a sandbox workload."
  }
}
variable "owner" {
  type        = string
  nullable    = false
  description = "Team identifier, never personal details."
  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,22}[a-z0-9]$", var.owner))
    error_message = "Use a 3 to 24 character team slug."
  }
}
variable "region" {
  type        = string
  nullable    = false
  default     = "fr-par"
  description = "Region reviewed for this pilot."
  validation {
    condition     = contains(["fr-par", "nl-ams", "pl-waw"], var.region)
    error_message = "Choose Paris, Amsterdam or Warsaw."
  }
}
variable "network" {
  type        = string
  nullable    = false
  description = "IPAM-approved, aligned /20 inside 10.0.0.0/8."
  validation {
    condition     = try(startswith(var.network, "10.") && cidrsubnet(var.network, 0, 0) == var.network && endswith(var.network, "/20"), false)
    error_message = "Use a canonical 10.x.y.0/20 aligned to a /20 boundary."
  }
}

locals {
  prefix = "ft-${var.name}-sbx"
  tags   = ["managed-by=terraform", "env=sandbox", "owner=${var.owner}", "workload=${var.name}"]
  networks = { for role, index in { app = 1, data = 2 } : role => {
    name             = "${local.prefix}-${role}"
    ipv4_subnet_cidr = cidrsubnet(var.network, 4, index)
    tags             = concat(local.tags, ["tier=${role}"])
  } }
  acls = {
    ipv4 = { default_policy = "drop", is_ipv6 = false }
    ipv6 = { default_policy = "drop", is_ipv6 = true }
  }
}
output "prefix" { value = local.prefix }
output "networks" { value = local.networks }
output "tags" { value = local.tags }
output "acls" { value = local.acls }
