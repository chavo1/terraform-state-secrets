terraform {
  backend "s3" {
    bucket       = "example-tfstate-prod"
    key          = "orders/network.tfstate"
    region       = "eu-central-1"
    encrypt      = true
    use_lockfile = true
  }
}
