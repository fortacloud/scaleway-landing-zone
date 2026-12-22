## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.16.5, < 2.0.0 |
| <a name="requirement_scaleway"></a> [scaleway](#requirement\_scaleway) | = 2.95.0 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_scaleway"></a> [scaleway](#provider\_scaleway) | 2.95.0 |

## Modules

| Name | Source | Version |
|------|--------|---------|
| <a name="module_blueprint"></a> [blueprint](#module\_blueprint) | ./modules/blueprint | n/a |
| <a name="module_boundary"></a> [boundary](#module\_boundary) | ./modules/vendor/vpc-acl | n/a |
| <a name="module_network"></a> [network](#module\_network) | ./modules/vendor/vpc | n/a |
| <a name="module_project"></a> [project](#module\_project) | ./modules/vendor/project | n/a |
| <a name="module_readers"></a> [readers](#module\_readers) | ./modules/vendor/iam-group | n/a |

## Resources

| Name | Type |
|------|------|
| [scaleway_iam_policy.read](https://registry.terraform.io/providers/scaleway/scaleway/2.95.0/docs/resources/iam_policy) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_name"></a> [name](#input\_name) | Workload slug without environment suffix. | `string` | n/a | yes |
| <a name="input_network"></a> [network](#input\_network) | IPAM-approved, aligned /20 inside 10.0.0.0/8. | `string` | n/a | yes |
| <a name="input_organization_id"></a> [organization\_id](#input\_organization\_id) | Explicit target Organization UUID. Use a dedicated test organization. | `string` | n/a | yes |
| <a name="input_owner"></a> [owner](#input\_owner) | Team identifier, never personal details. | `string` | n/a | yes |
| <a name="input_postgres_lab"></a> [postgres\_lab](#input\_postgres\_lab) | Allow the two documented IPv4 PostgreSQL lab flows between fixed host offsets. | `bool` | `false` | no |
| <a name="input_reader_application_id"></a> [reader\_application\_id](#input\_reader\_application\_id) | Optional existing IAM application UUID for project network inventory. No keys are issued. | `string` | `null` | no |
| <a name="input_region"></a> [region](#input\_region) | Region reviewed for this pilot. | `string` | `"fr-par"` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_handover"></a> [handover](#output\_handover) | Inventory only. Verify effective access separately. |
