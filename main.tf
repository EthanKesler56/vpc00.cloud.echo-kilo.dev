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

<<<<<<< HEAD

resource "aws_internet_gateway" "echo-kilo-test-igw" {
    vpc_id = aws_vpc.echo-kilo-test-vpc.id
    tags = {
        Name = "echo-kilo-test-igw"
    }
}

=======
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
>>>>>>> 744935e (added NAT gatway)

resource "aws_route_table" "echo-kilo-test-public-route-table" {
    vpc_id = aws_vpc.echo-kilo-test-vpc.id
    route {
        cidr_block = "0.0.0.0/0"
        gateway_id = aws_internet_gateway.echo-kilo-test-igw.id
    }
        tags = {
            Name = "echo-kilo-public-route-table"
        }

    }


<<<<<<< HEAD
=======

>>>>>>> 744935e (added NAT gatway)
resource "aws_route_table_association" "echo-kilo-test-vpc-to-internet-route-table" {
subnet_id = aws_subnet.echo-kilo-test-subnet01.id
route_table_id = aws_route_table.echo-kilo-test-public-route-table.id
}








resource "aws_subnet" "echo-kilo-test-subnet02" {
  vpc_id = aws_vpc.echo-kilo-test-vpc.id  
  cidr_block = "172.16.2.0/24" 
  tags = {
    Name = "echo-kilo-test-subnet02"
    Type = "Private"
  }
}


  
resource "aws_nat_gateway" "echo-kilo-test-ngw"{
    allocation_id = aws_eip.ngw-eip.id
    subnet_id = aws_subnet.echo-kilo-test-subnet01.id  
    depends_on = [ aws_internet_gateway.echo-kilo-test-igw ]

}

resource "aws_eip" "ngw-eip" {
    domain = "vpc"
    tags = {
     Name = "nat-gateway-vpc"
    }
}

resource "aws_route_table" "echo-kilo-test-private-route-table" {
    vpc_id = aws_vpc.echo-kilo-test-vpc.id
    route {
        cidr_block = "0.0.0.0/0"
        nat_gateway_id = aws_nat_gateway.echo-kilo-test-ngw.id
    }
}

<<<<<<< HEAD
resource "aws_route_table_association" "private-route-table" {
    subnet_id = aws_subnet.echo-kilo-test-subnet02.id
    route_table_id = aws_route_table.echo-kilo-test-private-route-table.id
=======

resource "aws_vpc_security_group_ingress_rule" "allow_traffic_from_my_ipv4" {
    security_group_id = aws_security_group.allow-443.id
    cidr_ipv4 = "79.127.136.113/32"
    ip_protocol = "-1"
}

resource "aws_eip" "echo-kilo-eip" {
    domain = "vpc"
    instance = aws_instance.backup-test-server.id
    
>>>>>>> 744935e (added NAT gatway)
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

resource "aws_iam_role_policy_attachment" "terraform-policy-attachment-S3Files" {
 role = aws_iam_role.terraform-role.name
 policy_arn = "arn:aws:iam::aws:policy/AmazonS3FilesClientFullAccess" 
}

resource "aws_iam_instance_profile" "terraform-instance-profile" {
    name = "terraform-instance-profile"
    role = aws_iam_role.terraform-role.name
}

resource "aws_security_group" "allow-outbound" {
    name = "allow-outbound" 
    vpc_id = aws_vpc.echo-kilo-test-vpc.id
    tags = {
        Name = "Allow outbound"
    }
}

resource "aws_vpc_security_group_egress_rule" "allow-443" {
    security_group_id = aws_security_group.allow-outbound.id
    cidr_ipv4 = aws_vpc.echo-kilo-test-vpc.cidr_block
    from_port = 443
    ip_protocol = "tcp"
    to_port = 443
}



resource "aws_vpc_security_group_egress_rule" "allow-80" {
    security_group_id = aws_security_group.allow-outbound.id
    cidr_ipv4 = aws_vpc.echo-kilo-test-vpc.cidr_block
    from_port = 80
    ip_protocol = "tcp"
    to_port = 80
}


resource "aws_instance" "backup-test-server" {
    instance_type = "t2.micro"
    ami = "ami-0f8a61b66d1accaee"
    subnet_id = aws_subnet.echo-kilo-test-subnet02.id
    iam_instance_profile = aws_iam_instance_profile.terraform-instance-profile.name
    tags = {
        Name = "backup-test-server"
        Operating_System = "Ubuntu_Server_24.04"
    }
   
    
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