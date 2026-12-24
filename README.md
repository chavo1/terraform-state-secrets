# Terraform state and secrets

[![check](https://github.com/chavo1/terraform-state-secrets/actions/workflows/check.yml/badge.svg)](https://github.com/chavo1/terraform-state-secrets/actions/workflows/check.yml)

Examples for the article [Your state file is a breach waiting for a reader](https://chavo.eu/2026/12/24/terraform-state-secrets/).

You need [OpenTofu](https://opentofu.org/docs/intro/install/) 1.11 or later (tested with 1.13.13), `jq` and `make`.

```bash
git clone https://github.com/chavo1/terraform-state-secrets.git
cd terraform-state-secrets
make check
```

| Folder | What it shows | Creates cloud resources |
| --- | --- | --- |
| `leaky-state` | A redacted output whose password is still in state | No |
| `encrypted-state` | OpenTofu encrypting state and plan files | No |
| `ephemeral-secret` | A password that never reaches state | Yes, on AWS, if you apply it |
| `s3-backend` | Remote state with S3 locking | Template: use your own bucket |

## See the leak

```bash
cd leaky-state
tofu init && tofu apply
tofu state pull | jq -r '.resources[].instances[].attributes.result'
```

## Encrypt the state

```bash
cd ../encrypted-state
export TF_VAR_state_passphrase='choose-a-long-passphrase'
tofu init && tofu apply
```

Open `terraform.tfstate` afterwards. Its contents are no longer readable. This syntax works in OpenTofu, not in Terraform.

## How this repo is checked

`make check` runs the same steps as the pipeline: formatting, validation and tests. Tool versions and GitHub Actions are pinned, provider checksums are locked, and the pipeline has read-only permissions and no cloud credentials.

This is a teaching example, not a production module. Never commit state files, plans or passphrases.

## License

MIT
