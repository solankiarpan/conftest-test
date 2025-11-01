terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
  
  # Skip credential validation for demo purposes
  skip_credentials_validation = true
  skip_requesting_account_id  = true
  skip_metadata_api_check     = true
  access_key                  = "mock_access_key"
  secret_key                  = "mock_secret_key"
}

resource "aws_s3_bucket" "example" {
  bucket = "my-test-bucket"
  
  tags = {
    Environment = "dev"
    Name        = "My bucket"
  }
}

resource "aws_s3_bucket" "public_bucket" {
  bucket = "my-public-bucket"
  
  tags = {
    Environment = "prod"
    # Missing Name tag - should trigger violation!
  }
}

resource "aws_instance" "web" {
  ami           = "ami-0c55b159cbfafe1f0"
  instance_type = "t2.micro"
  
  tags = {
    Name = "web-server"
    # Missing Environment tag - should trigger violation!
  }
}

resource "aws_security_group" "allow_all" {
  name        = "allow_all"
  description = "Allow all inbound traffic"

  ingress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]  # This should trigger violation!
  }

  tags = {
    Name        = "allow_all"
    Environment = "dev"
  }
}
