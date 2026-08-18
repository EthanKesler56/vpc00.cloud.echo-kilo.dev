provider "aws" {
     region = "us-east-1"
 }

resource "aws_vpc" "echo-kilo-test-vpc" {
    cidr_block = "172.16.0.0/22"
    enable_dns_hostnames = true    
    tags =  { 
        Name = "Test Environment"
    }
}

resource "aws_subnet" "echo-kilo-test-subnet01" {
  vpc_id = aws_vpc.echo-kilo-test-vpc.id  
  cidr_block = "172.16.1.0/24"
  tags = {
    Name = "echo-kilo-test-subnet01"
  }
}
  
resource "aws_internet_gateway" "echo-kilo-test-igw"{
vpc_id = aws_vpc.echo-kilo-test-vpc.id
tags = {
    Name = "echo-kilo-test-igw"
}

}

resource "aws_route_table" "echo-kilo-test-route-table" {
    vpc_id = aws_vpc.echo-kilo-test-vpc.id
    route {
        cidr_block = "0.0.0.0/0"
        gateway_id = aws_internet_gateway.echo-kilo-test-igw.id
    }
        tags = {
            Name = "echo-kilo-route-table"
        }

    }
resource "aws_route_table_association" "echo-kilo-test-vpc-to-internet-route-table" {
subnet_id = aws_subnet.echo-kilo-test-subnet01.id
route_table_id = aws_route_table.echo-kilo-test-route-table.id
}

resource "aws_security_group" "allow-443" {
    name = "allow-443"
    description = "Allow 443 outbound"
    vpc_id = aws_vpc.echo-kilo-test-vpc.id
    tags = {
        Name = "echo-kilo-test-vpc"
    }
}

resource "aws_vpc_security_group_egress_rule" "allow_443_ipv4" {
    security_group_id = aws_security_group.allow-443.id
    cidr_ipv4 = "0.0.0.0/0"
    from_port = 443
    ip_protocol = "tcp"
    to_port = 443
}


resource "aws_vpc_security_group_ingress_rule" "allow_traffic_from_my_ipv4" {
    security_group_id = aws_security_group.allow-443.id
    cidr_ipv4 = "50.5.80.60/32"
    ip_protocol = "-1"
}

resource "aws_eip" "echo-kilo-eip" {
    domain = "vpc"
    instance = aws_instance.backup-test-server.id
    
}

resource "aws_iam_role" "terraform-role" {
    name = "terraform-role" 
    assume_role_policy = jsonencode({
        "Version": "2012-10-17",
        "Statement": [
            {
                "Action": "sts:AssumeRole",
                "Principal": {
                    "Service": "ec2.amazonaws.com"
                },
            "Effect": "Allow"
            

            }
        ]

    })
}

resource "aws_iam_role_policy_attachment" "terraform-policy-attachment" {
    role = aws_iam_role.terraform-role.name
    policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "terraform-instance-profile" {
    name = "terraform-instance-profile"
    role = aws_iam_role.terraform-role.name
}








resource "aws_instance" "backup-test-server" {
    instance_type = "t2.micro"
    ami = "ami-0bdc7d025135d7b49"
    subnet_id = aws_subnet.echo-kilo-test-subnet01.id
    iam_instance_profile = aws_iam_instance_profile.terraform-instance-profile.name
    tags = {
        Name = "backup-test-server"
        Operating_System = "Ubuntu_Server_24.04"
    }
    vpc_security_group_ids = [ aws_security_group.allow-443.id ]
    
}

