#!/usr/bin/env bash
set -euo pipefail
sha256sum -c vendor.sha256
terraform fmt -check
terraform fmt -check tests
terraform fmt -check -recursive modules/blueprint
terraform -chdir=modules/blueprint validate
terraform -chdir=modules/blueprint test
python3 -m unittest discover -s tests -p 'test_*.py'
terraform init -input=false -backend=false -lockfile=readonly
terraform validate
terraform test
