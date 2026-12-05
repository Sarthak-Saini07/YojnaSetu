terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

# Fetch the latest official Ubuntu 24.04 LTS (Noble Numbat) AMI from Canonical
data "aws_ami" "ubuntu_24_04" {
  most_recent = true
  owners      = ["099720109477"] # Canonical

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# Security Group for YojnaSetu App and Ops EC2 instances
resource "aws_security_group" "yojnasetu_sg" {
  name        = "yojnasetu-devops-sg"
  description = "Allow SSH, HTTP, HTTPS, and Nagios NRPE traffic for YojnaSetu"

  # SSH
  ingress {
    description = "SSH access"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # HTTP
  ingress {
    description = "HTTP web traffic and Nagios UI"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # HTTPS
  ingress {
    description = "HTTPS traffic"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Nagios NRPE
  ingress {
    description = "Nagios NRPE agent port"
    from_port   = 5666
    to_port     = 5666
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # All outbound egress
  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name    = "yojnasetu-devops-sg"
    Project = "YojnaSetu"
  }
}

# Instance 1: Application Server (FastAPI + React + Nginx + PM2 + Puppet)
resource "aws_instance" "app_server" {
  ami                    = data.aws_ami.ubuntu_24_04.id
  instance_type          = var.instance_type
  key_name               = var.key_name
  vpc_security_group_ids = [aws_security_group.yojnasetu_sg.id]

  tags = {
    Name    = "YojnaSetu-App-Server"
    Role    = "app"
    Project = "YojnaSetu"
  }
}

# Instance 2: Operations / Monitoring Server (Nagios + Apache2)
resource "aws_instance" "ops_server" {
  ami                    = data.aws_ami.ubuntu_24_04.id
  instance_type          = var.instance_type
  key_name               = var.key_name
  vpc_security_group_ids = [aws_security_group.yojnasetu_sg.id]

  tags = {
    Name    = "YojnaSetu-Ops-Server"
    Role    = "ops"
    Project = "YojnaSetu"
  }
}

