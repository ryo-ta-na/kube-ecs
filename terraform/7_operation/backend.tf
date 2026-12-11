# file: backend.tf

terraform {
    backend "s3" {
        bucket = "REPLACE-ME-tfstate-example"
        key = "7_operation/terraform.tfstate"
        region = "ap-northeast-1"
        encrypt = true
        use_lockfile = true
    }
}