#! /usr/bin/env bash


# stop the script if a command fails (e), uses a variable that was not set (u)
# a failure in the middle still counts as a failure (o)
set -euo pipefail


# finds the top level of my project and cds into it before running the script
cd "$(git rev-parse --show-toplevel)"


# checks all folders for messy syntax
terraform fmt -check -recursive



for dir in bootstrap infra; do
  #because bucket does not yet exist
  terraform -chdir="$dir" init -backend=false > /dev/null
  terraform -chdir="$dir" validate
done


(cd infra && tflint --init > /dev/null && tflint)