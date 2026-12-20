terraform {
  backend "s3" {                                    # I'm keeping state in s3
    bucket       = "<your-state-bucket>"            #get this from outputs
    key          = "journal/prod/terraform.tfstate" #path and file inside the bucket
    region       = "us-east-2"
    encrypt      = true
    use_lockfile = true #the file that allows only one write to state at a time
  }
}