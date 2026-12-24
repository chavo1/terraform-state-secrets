#!/usr/bin/env bash
# Proves both claims: the leaky state holds the password, the encrypted one does not.
# Works in a temporary folder and creates no cloud resources.
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

export TF_VAR_state_passphrase="${TF_VAR_state_passphrase:-example-passphrase-for-tests}"

for dir in leaky-state encrypted-state; do
  mkdir "$work/$dir"
  cp "$here/$dir/"*.tf "$here/$dir/.terraform.lock.hcl" "$work/$dir/"
  tofu -chdir="$work/$dir" init -input=false > /dev/null
  tofu -chdir="$work/$dir" apply -input=false -auto-approve > /dev/null
done

if ! grep -q '"result":' "$work/leaky-state/terraform.tfstate"; then
  echo "Expected a plain-text password in the leaky state." >&2
  exit 1
fi
echo "leaky-state: the password is readable in the state file"

if grep -q 'random_password' "$work/encrypted-state/terraform.tfstate"; then
  echo "Expected the encrypted state to be unreadable." >&2
  exit 1
fi
echo "encrypted-state: the state file reveals nothing about its resources"
