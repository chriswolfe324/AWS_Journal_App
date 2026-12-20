# this block turns on TFLint's rules about Terraform
plugin "terraform" { 
    enabled = true
    preset  = "recommended"    # the standard bundle of TFLint's TF rules
}


# this block is for TFLint's pack of rules that knows AWS
plugin "aws" {
    enabled = true
    version = "0.50.0"
    source  = "github.com/terraform-linters/tflint-ruleset-aws" #where to download these AWS rules
}


# this block turns off the rule that complains about unused variables
rule "terraform_unused_declarations" {
    enabled = false
}