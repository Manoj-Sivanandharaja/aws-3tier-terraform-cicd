terraform {
  required_version = ">= 1.11.0"

  backend "s3" {
    bucket       = "manoj-tf-3tier-state-1796048267"
    key          = "dev/terraform.tfstate"
    region       = "ap-south-1"
    use_lockfile = true
    encrypt      = true
  }
}
