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
    Type = "Public"
  }
}

resource "aws_subnet" "echo-kilo-test-subnet02" {
  vpc_id = aws_vpc.echo-kilo-test-vpc.id  
  cidr_block = "172.16.2.0/24" 
  tags = {
    Name = "echo-kilo-test-subnet02"
    Type = "Private"
  }
}


resource "aws_internet_gateway" "echo-kilo-test-igw" {
    vpc_id = aws_vpc.echo-kilo-test-vpc.id
    tags = {
        Name = "echo-kilo-test-igw"
    }
}


  
resource "aws_nat_gateway" "echo-kilo-test-ngw"{
    allocation_id = aws_eip.echo-kilo-eip.id
    subnet_id = aws_subnet.echo-kilo-test-subnet01.id  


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

resource "aws_route_table_association" "echo-kilo-test-vpc-subnet02-route-table" {
  subnet_id = aws_subnet.echo-kilo-test-subnet02.id
  route_table_id = aws_nat_gateway.echo-kilo-test-ngw.id
}



resource "aws_security_group" "allow-443" {
    name = "allow-443"
    description = "Allow 443 outbound"
    vpc_id = aws_vpc.echo-kilo-test-vpc.id
    tags = {
        Name = "echo-kilo-test-vpc"
    }
}

resource "aws_vpc_security_group_egress_rule" "allow_all" {
    security_group_id = aws_security_group.allow-443.id
    cidr_ipv4 = "0.0.0.0/0"
    ip_protocol = "-1"
    
}


resource "aws_vpc_security_group_ingress_rule" "allow_traffic_from_my_ipv4" {
    security_group_id = aws_security_group.allow-443.id
    cidr_ipv4 = "79.127.136.113/32"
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
    ami = "ami-0f8a61b66d1accaee"
    subnet_id = aws_subnet.echo-kilo-test-subnet01.id
    iam_instance_profile = aws_iam_instance_profile.terraform-instance-profile.name
    tags = {
        Name = "backup-test-server"
        Operating_System = "Ubuntu_Server_24.04"
    }
    vpc_security_group_ids = [ aws_security_group.allow-443.id ]
    
}

resource "aws_s3_bucket" "echo-kilo-test-vpc-new-bucket" {
    provider = aws.us-east-1
    bucket = "echo-kilo-test-vpc-new-bucket"
    tags = {
        Name = "terraform-test-bucket"
        Environment = "testing"
    }
}





resource "aws_iam_policy" "terraform-test-bucket-policy" {
  name = "s3_access"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
        {
            Effect = "Allow"
            Action = [
                "s3:GetObject",
                "s3:PutObject",
                "s3:DeleteObject"
            ]
            Resource = [
                "${aws_s3_bucket.echo-kilo-test-vpc-new-bucket.arn}/*"
            ]
        }
    ]
  })
}

resource "aws_iam_role" "terraform-role-s3" {
    name = "terraform-role-s3" 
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

resource "aws_iam_policy_attachment" "terraform-s3-testing" {
    name = aws_iam_role.terraform-role.name
    policy_arn = aws_iam_policy.terraform-test-bucket-policy.arn
    roles = [aws_iam_role.terraform-role-s3.name]
}