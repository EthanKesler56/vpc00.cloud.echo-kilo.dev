terraform {
    required_providers {
        aws = {
            source = "hashicorp/aws"
            version = "~> 6.47"
            
        }
         
    }
    required_version = ">= 1.5.0"
}

provider "aws" {
    alias = "us-east-1"
    region = "us-east-1"
}

data "aws_caller_identity" "current" {}

data "aws_s3_bucket" "education-nuc01-home-echo-kilo-dev" {
    bucket = "education.nuc01.home.echo-kilo.dev"
}


data "aws_secretsmanager_secret" "test" {
    name = "Test"
}