terraform {
backend "s3" {
bucket = "reshma-tfstate-2026"
key = "terraform.tfstate"
region = "ap-southeast-2"
use_lockfile = true
}
}

provider "aws" {
region = "ap-southeast-2"
}

resource "aws_vpc" "my_vpc" {
cidr_block = "10.0.0.0/16"
tags = { Name = "vpc-new" }
}

resource "aws_subnet" "public" {
vpc_id = aws_vpc.my_vpc.id
cidr_block = "10.0.1.0/24"
map_public_ip_on_launch = true
}

resource "aws_internet_gateway" "igw" {
vpc_id = aws_vpc.my_vpc.id
}

resource "aws_route_table" "public" {
vpc_id = aws_vpc.my_vpc.id
route {
cidr_block = "0.0.0.0/0"
gateway_id = aws_internet_gateway.igw.id
}
}

resource "aws_route_table_association" "public" {
subnet_id = aws_subnet.public.id
route_table_id = aws_route_table.public.id
}

resource "aws_security_group" "web" {
name = "web-sg"
vpc_id = aws_vpc.my_vpc.id

ingress {
from_port = 22
to_port = 22
protocol = "tcp"
cidr_blocks = ["0.0.0.0/0"]
}

ingress {
from_port = 80
to_port = 80
protocol = "tcp"
cidr_blocks = ["0.0.0.0/0"]
}

egress {
from_port = 0
to_port = 0
protocol = "-1"
cidr_blocks = ["0.0.0.0/0"]
}
}

resource "aws_instance" "web" {
ami = "ami-0edd0480cb423ddb7"
instance_type = "t3.micro"
key_name = "linux-key"
subnet_id = aws_subnet.public.id
vpc_security_group_ids = [aws_security_group.web.id]
depends_on = [aws_route_table_association.public]
tags = { Name = "web-server" }
}

output "web_public_ip" {
value = aws_instance.web.public_ip
}

