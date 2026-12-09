#=======================================================
# Terraform & Provider Block
#=======================================================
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

#===========================================================
# Create the vpc
#===========================================================
resource "aws_vpc" "terraform_vpc" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true
  instance_tenancy     = "default"

  tags = {
    Name    = "terraformvpc"
    Managed = "Terraform"
  }
}

#============================================================
# Create Internet GATEWAY
#==============================================================

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.terraform_vpc.id

  tags = {
    Name = "terraformvpc-igw"
  }
}

#=============================================================
# create Public subnet
#=============================================================

resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.terraform_vpc.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "ap-south-1b"
  map_public_ip_on_launch = true

  tags = {
    Name = "terraform-public-subnet"
    Type = "Public"
  }
}

#=============================================================
# create Private subnet
#=============================================================

resource "aws_subnet" "private" {
  vpc_id                  = aws_vpc.terraform_vpc.id
  cidr_block              = "10.0.2.0/24"
  availability_zone       = "ap-south-1b"
  map_public_ip_on_launch = false

  tags = {
    Name = "terraform-private-subnet"
    Type = "Private"
  }
}

#===============================================================
# Create Route table for Public
#===============================================================

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.terraform_vpc.id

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

#===============================================================
# Create Route table for Private
#===============================================================

resource "aws_route_table" "private" {
  vpc_id = aws_vpc.terraform_vpc.id


  tags = {
    Name = "terraformvpc-private-route"
  }
}

resource "aws_route_table_association" "private" {
  subnet_id      = aws_subnet.private.id
  route_table_id = aws_route_table.private.id
}

# =========================================================
# SECURITY GROUP for public subnets
# =========================================================


resource "aws_security_group" "public_ec2_sg" {
  name        = "terraform-public_ec2-sg"
  vpc_id      = aws_vpc.terraform_vpc.id
  description = "Security group for public EC2"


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
    Name = "terraform-public_ec2-sg"
  }
}


# =========================================================
# PRIVATE EC2 SECURITY GROUP
# =========================================================

resource "aws_security_group" "private_ec2_sg" {
  name        = "terraform-private-ec2-sg"
  description = "Security group for private EC2"
  vpc_id      = aws_vpc.terraform_vpc.id

  # SSH access only from Public EC2 Security Group
  ingress {
    description     = "SSH from Public EC2"
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    security_groups = [aws_security_group.public_ec2_sg.id]
  }

  # HTTP access only from Public EC2 Security Group
  ingress {
    description     = "HTTP from Public EC2"
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [aws_security_group.public_ec2_sg.id]
  }

  # Allow outbound traffic
  egress {
    description = "Allow outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name    = "terraform-private-ec2-sg"
    Type    = "Private"
    Managed = "Terraform"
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
# Create  Public EC2 instance on UBUNTU 24.04
# =========================================================

resource "aws_instance" "ubuntu24" {
  ami           = data.aws_ami.ubuntu24.id
  instance_type = "t3.micro"

  subnet_id              = aws_subnet.public.id
  vpc_security_group_ids = [aws_security_group.public_ec2_sg.id]

  key_name = data.aws_key_pair.terraformkey.key_name

  root_block_device {
    volume_size = 10
    volume_type = "gp3"
  }

  tags = {
    Name    = "terraform-ubuntu24-public"
    OS      = "Ubuntu 24.04 LTS"
    Managed = "Terraform"
  }
}
# =========================================================
# Create  Private EC2 instance on UBUNTU 24.04
# =========================================================

resource "aws_instance" "private_ubuntu24" {
  ami           = data.aws_ami.ubuntu24.id
  instance_type = "t3.micro"

  subnet_id              = aws_subnet.private.id
  vpc_security_group_ids = [aws_security_group.private_ec2_sg.id]

  key_name = data.aws_key_pair.terraformkey.key_name

  root_block_device {
    volume_size = 10
    volume_type = "gp3"
  }

  tags = {
    Name    = "terraform-ubuntu24-private"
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
  value = aws_vpc.terraform_vpc.id
}

output "public_instance_id" {
  value = aws_instance.ubuntu24.id
}

output "public_instance_ip" {
  value = aws_instance.ubuntu24.public_ip
}

output "private_instance_id" {
  value = aws_instance.private_ubuntu24.id
}

output "private_instance_ip" {
  value = aws_instance.private_ubuntu24.private_ip
}

output "s3_bucket_name" {
  value = aws_s3_bucket.terraformbucket.bucket
}
# Jenkins webhook automation test
output "ssh_command_ubuntu24" {
  description = "SSH command to connect to Ubuntu 24.04 EC2"
  value       = "ssh -i terraformkey.pem ubuntu@${aws_instance.ubuntu24.public_ip}"
}
