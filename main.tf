terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }

  required_version = ">= 1.6.0"
}

provider "aws" {
  region = var.aws_region
}

resource "aws_vpc" "poc" {
  cidr_block = "10.0.0.0/16"

  tags = {
    Name = "terraform-poc-vpc"
  }
}

resource "aws_subnet" "poc" {
  vpc_id                  = aws_vpc.poc.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "${var.aws_region}a"
  map_public_ip_on_launch = true

  tags = {
    Name = "terraform-poc-subnet"
  }
}

resource "aws_security_group" "poc" {
  name   = "terraform-poc-sg"
  vpc_id = aws_vpc.poc.id

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "terraform-poc-sg"
  }
}

# Data source to dynamically fetch the latest Ubuntu 22.04 AMI
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# Internet Gateway to allow communication between the VPC and the internet
resource "aws_internet_gateway" "poc" {
  vpc_id = aws_vpc.poc.id

  tags = {
    Name = "terraform-poc-igw"
  }
}

# Route Table to route internet-bound traffic through the Internet Gateway
resource "aws_route_table" "poc" {
  vpc_id = aws_vpc.poc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.poc.id
  }

  tags = {
    Name = "terraform-poc-rt"
  }
}

# Associate the Route Table with our public Subnet
resource "aws_route_table_association" "poc" {
  subnet_id      = aws_subnet.poc.id
  route_table_id = aws_route_table.poc.id
}

# EC2 Instance resource
resource "aws_instance" "poc" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.poc.id
  vpc_security_group_ids = [aws_security_group.poc.id]

  # Optional: Automatically assign public IP (already configured on the subnet, but good practice)
  associate_public_ip_address = true

  tags = {
    Name = "terraform-poc-ec2"
  }
}