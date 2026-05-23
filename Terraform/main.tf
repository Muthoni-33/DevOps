provider "aws" {
  region = "eu-central-1"
}
resource "aws_vpc" "vpc" {
  cidr_block = "10.0.0.0/16"
  tags = {
    Name = "vpc"
  }
}
resource "aws_internet_gateway" "IGW" {
  vpc_id = aws_vpc.vpc.id
  tags = {
    Name = "IGW"
  }
}
data "aws_availability_zones" "az" {}

resource "aws_subnet" "public" {
  vpc_id = aws_vpc.vpc.id
  cidr_block = "10.0.1.0/24"
  availability_zone = data.aws_availability_zones.az.names[0]
  map_public_ip_on_launch = True
  tags = {
    Name = "public"
    "kubernetes.io/cluster/cluster-name "= "shared"
    "kubernetes.io/role/elb" = "1"
  }
}
resource "aws_subnet" "private" {
  vpc_id = aws_vpc.vpc.id
  cidr_block = "10.0.2.0/24"
  availability_zone = "eu-central-1a"
  map_public_ip_on_launch = False
  tags = {
    Name = "private"
    "kubernetes.io/cluster/cluster-name "= "shared"
    "kubernetes.io/role/internal-elb "= "1"
  }
}
resource "aws_route_table" "public-rtb" {
  vpc_id = aws_vpc.vpc.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.IGW.id
  }
  tags = {
    Name = "public-rtb"
  }
}
resource "aws_route_table" "private-rtb" {
  vpc_id = aws_vpc.vpc.id
  route {
    cidr_block = "0.0.0.0/"
    nat_gateway_id = aws_nat_gateway.nat.id
  }
  tags = {
    Name = "private-rtb"
  }
}
resource "aws_eip" "eip" {
  domain = "vpc"
}
resource "aws_nat_gateway" "nat" {
  allocation_id = aws_eip.eip.id
  subnet_id = aws_subnet.public.id
  tags = {
    Name ="nat"
  }
  depends_on = [aws_internet_gateway.IGW]
}
resource "aws_route_table_association" "public_assoc" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public-rtb.id
}

resource "aws_route_table_association" "private_assoc" {
  subnet_id      = aws_subnet.private.id
  route_table_id = aws_route_table.private-rtb.id
}
resource "aws_security_group" "sg" {
  vpc_id = aws_vpc.vpc.id
  ingress {
    from_port =80
    to_port = 80
    protocol = "TCP"
    cidr_blocks = [0.0.0.0/0]
  }
  ingress {
    from_port =22
    to_port = 22
    protocol = "TCP"
    cidr_blocks = [22.32.25.32/32]
  }
  egress {
    from_port = 0
    to_port = 0
    protocol = "-1"
    cidr_blocks = [0.0.0.0/0]
  }
}

resource "aws_key_pair" "Macho" {
  key_name = "Maitho"
  public_key = file("~/.shh/Maitho.Pub")
}
resource "aws_instance" "web" {
  ami = ""
  instance_type = "t2-micro"
  key_name = aws_key_pair.Macho.key_name
  vpc_security_group_ids = [aws_security_group.sg.id]
  provisioner "remote-exec" {
    inliner=[
      "sudo apt update",
      "sudo install docker.io"
    ]
  }
  tags = {
    Name = "web"
  }
}
# No need to create the EKS since most of the time the Modules from the Terraform Registry are more preferred