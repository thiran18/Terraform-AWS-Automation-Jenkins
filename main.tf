# =========================================================
# Terraform and Provider Block
# =========================================================
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "ap-south-1"
}

# =========================================================
# EXISTING AWS KEY PAIR
# =========================================================

# The key pair must already exist in AWS with this name.
# Your private key stays on your laptop as terraformkey.pem.

data "aws_key_pair" "terraformkey" {
  key_name = "terraform"
}

# =========================================================
# VPC
# =========================================================

resource "aws_vpc" "terraformvpc" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name    = "terraformvpc"
    Managed = "Terraform"
  }
}

# =========================================================
# INTERNET GATEWAY
# =========================================================

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.terraformvpc.id

  tags = {
    Name = "terraformvpc-igw"
  }
}

# =========================================================
# PUBLIC SUBNET
# =========================================================

resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.terraformvpc.id
  cidr_block              = "10.0.1.0/24"
  map_public_ip_on_launch = true
  availability_zone       = "ap-south-1a"

  tags = {
    Name = "terraformvpc-public-subnet"
    Type = "Public"
  }
}

# =========================================================
# PRIVATE SUBNET
# =========================================================

resource "aws_subnet" "private" {
  vpc_id                  = aws_vpc.terraformvpc.id
  cidr_block              = "10.0.2.0/24"
  availability_zone       = "ap-south-1b"
  map_public_ip_on_launch = false

  tags = {
    Name = "terraformvpc-private-subnet"
    Type = "Private"
  }
}

# =========================================================
# Public ROUTE TABLE
# =========================================================

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.terraformvpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }

  tags = {
    Name = "terraformvpc-public-route"
  }
}

resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}

# =========================================================
# Private ROUTE TABLE
# =========================================================

resource "aws_route_table" "private" {
  vpc_id = aws_vpc.terraformvpc.id


  tags = {
    Name = "terraformvpc-private-route"
  }
}

resource "aws_route_table_association" "private" {
  subnet_id      = aws_subnet.private.id
  route_table_id = aws_route_table.private.id
}

# =========================================================
# SECURITY GROUP
# =========================================================

resource "aws_security_group" "ec2_sg" {
  name   = "terraform-ec2-sg"
  vpc_id = aws_vpc.terraformvpc.id

  # SSH
  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # HTTP
  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # HTTPS
  ingress {
    description = "HTTPS"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Outbound
  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "terraform-ec2-sg"
  }
}

# =========================================================
# UBUNTU 24.04 LTS AMI
# =========================================================

data "aws_ami" "ubuntu24" {
  most_recent = true

  # Canonical Ubuntu
  owners = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  filter {
    name   = "root-device-type"
    values = ["ebs"]
  }
}



# =========================================================
# Create EC2 instance on UBUNTU 24.04
# =========================================================

resource "aws_instance" "ubuntu24" {
  ami           = data.aws_ami.ubuntu24.id
  instance_type = "t3.micro"

  subnet_id              = aws_subnet.public.id
  vpc_security_group_ids = [aws_security_group.ec2_sg.id]

  key_name = data.aws_key_pair.terraformkey.key_name

  root_block_device {
    volume_size = 10
    volume_type = "gp3"
  }

  tags = {
    Name    = "terraform-ubuntu24"
    OS      = "Ubuntu 24.04 LTS"
    Managed = "Terraform"
  }
}


# =========================================================
# S3 BUCKET
# =========================================================


resource "aws_s3_bucket" "terraformbucket" {
  bucket = "my-terraform-project-2026-unique-180405"

  tags = {
    Name    = "My bucket"
    Managed = "Terraform"
  }
}

# =========================================================
# OUTPUTS
# =========================================================

output "vpc_id" {
  value = aws_vpc.terraformvpc.id
}

output "ubuntu24_instance_id" {
  value = aws_instance.ubuntu24.id
}

output "ubuntu24_public_ip" {
  value = aws_instance.ubuntu24.public_ip
}

output "ubuntu24_private_ip" {
  value = aws_instance.ubuntu24.private_ip
}

output "s3_bucket_name" {
  value = aws_s3_bucket.terraformbucket.bucket
}

# Jenkins webhook automation test
output "ssh_command_ubuntu24" {
  description = "SSH command to connect to Ubuntu 24.04 EC2"
  value       = "ssh -i terraformkey.pem ubuntu@${aws_instance.ubuntu24.public_ip}"
}

