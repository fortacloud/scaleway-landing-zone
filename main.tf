terraform {
  required_version = ">= 1.16.5, < 2.0.0"
  required_providers {
    scaleway = {
      source  = "scaleway/scaleway"
      version = "= 2.95.0"
    }
  }
}

variable "organization_id" {
  type        = string
  nullable    = false
  description = "Explicit target Organization UUID. Use a dedicated test organization."
}
variable "name" {
  type        = string
  nullable    = false
  description = "Workload slug without environment suffix."
}
variable "owner" {
  type        = string
  nullable    = false
  description = "Team identifier, never personal details."
}
variable "region" {
  type        = string
  nullable    = false
  default     = "fr-par"
  description = "Region reviewed for this pilot."
}
variable "network" {
  type        = string
  nullable    = false
  description = "IPAM-approved, aligned /20 inside 10.0.0.0/8."
}

module "blueprint" {
  source          = "./modules/blueprint"
  name            = var.name
  organization_id = var.organization_id
  region          = var.region
  network         = var.network
  owner           = var.owner
}
module "project" {
  source          = "./modules/vendor/project"
  name            = module.blueprint.prefix
  description     = "Forta sandbox managed by ${var.owner}"
  organization_id = var.organization_id
}
module "network" {
  source                           = "./modules/vendor/vpc"
  name                             = module.blueprint.prefix
  region                           = var.region
  tags                             = module.blueprint.tags
  project_id                       = module.project.id
  enable_routing                   = true
  enable_custom_routes_propagation = true
  enable_transitivity              = false
  private_networks                 = module.blueprint.networks
}
module "boundary" {
  source = "./modules/vendor/vpc-acl"
  vpc_id = module.network.id
  region = var.region
  acls   = local.network_acls
}
module "readers" {
  application_ids = local.reader_apps
  source          = "./modules/vendor/iam-group"
  organization_id = var.organization_id
  name            = "${module.blueprint.prefix}-network-readers"
  tags            = module.blueprint.tags
  description     = "Project network readers. Membership managed by Terraform."
}
resource "scaleway_iam_policy" "read" {
  name            = "${module.blueprint.prefix}-vpc-read"
  organization_id = var.organization_id
  group_id        = module.readers.id
  tags            = module.blueprint.tags
  rule {
    project_ids          = [module.project.id]
    permission_set_names = ["VPCReadOnly"]
  }
}
output "handover" {
  description = "Inventory only. Verify effective access separately."
  value = {
    project_id   = module.project.id
    project_name = module.project.name
    vpc_id       = module.network.id
    network_ids  = module.network.private_network_ids
    cidrs        = { for k, v in module.blueprint.networks : k => v.ipv4_subnet_cidr }
    acl_ids      = module.boundary.ids
    region       = var.region
    group_id     = module.readers.id
    owner        = var.owner
  }
}
