terraform {
  backend "s3" {
    bucket = "carbon-redis-tfstate"
    key    = "redis-project/terraform.tfstate"
    region = "us-east-1"
  }
}