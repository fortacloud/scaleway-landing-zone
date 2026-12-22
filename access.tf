variable "postgres_lab" {
  description = "Allow the two documented IPv4 PostgreSQL lab flows between fixed host offsets."
  type        = bool
  default     = false
  nullable    = false
}

variable "reader_application_id" {
  description = "Optional existing IAM application UUID for project network inventory. No keys are issued."
  type        = string
  default     = null
  validation {
    condition = var.reader_application_id == null ? true : (
      can(regex("^[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}$", var.reader_application_id)) &&
      var.reader_application_id != "00000000-0000-0000-0000-000000000000"
    )
    error_message = "Use one nonzero lowercase test application UUID or null."
  }
}

locals {
  reader_apps = var.reader_application_id == null ? [] : [var.reader_application_id]
  app_host    = "${cidrhost(module.blueprint.networks.app.ipv4_subnet_cidr, 10)}/32"
  db_host     = "${cidrhost(module.blueprint.networks.data.ipv4_subnet_cidr, 10)}/32"
  # Stateless filtering requires the reverse tuple. Restrict both hosts and both port ranges.
  postgres_rules = var.postgres_lab ? [
    {
      protocol         = "TCP"
      action           = "accept"
      source_cidr      = local.app_host
      destination_cidr = local.db_host
      src_port_low     = 49152
      src_port_high    = 65535
      dst_port_low     = 5432
      dst_port_high    = 5432
    },
    {
      protocol         = "TCP"
      action           = "accept"
      source_cidr      = local.db_host
      destination_cidr = local.app_host
      src_port_low     = 5432
      src_port_high    = 5432
      dst_port_low     = 49152
      dst_port_high    = 65535
    }
  ] : []
  network_acls = merge(module.blueprint.acls, {
    ipv4 = merge(module.blueprint.acls.ipv4, { rules = local.postgres_rules })
  })
}
