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


resource "aws_internet_gateway" "echo-kilo-test-igw" {
    vpc_id = aws_vpc.echo-kilo-test-vpc.id
    tags = {
        Name = "echo-kilo-test-igw"
    }
}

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

resource "aws_route_table_association" "echo-kilo-test-vpc-to-internet-route-table" {
subnet_id = aws_subnet.echo-kilo-test-subnet01.id
route_table_id = aws_route_table.echo-kilo-test-public-route-table.id
}


resource "aws_nat_gateway" "echo-kilo-test-ngw"{
    allocation_id = aws_eip.ngw-eip.id
    subnet_id = aws_subnet.echo-kilo-test-subnet01.id  


}
resource "aws_eip" "ngw-eip" {
    domain = "vpc"
    tags = {
     Name = "nat-gateway-vpc"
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



resource "aws_route_table" "echo-kilo-test-private-route-table" {
    vpc_id = aws_vpc.echo-kilo-test-vpc.id
    route {
        cidr_block = "0.0.0.0/0"
        nat_gateway_id = aws_nat_gateway.echo-kilo-test-ngw.id
    }
}

resource "aws_route_table_association" "private-route-table" {
    subnet_id = aws_subnet.echo-kilo-test-subnet02.id
    route_table_id = aws_route_table.echo-kilo-test-private-route-table.id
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


resource "aws_security_group" "security-group-one" {
    name = "security-group-one" 
    vpc_id = aws_vpc.echo-kilo-test-vpc.id
    tags = {
        Name = "security-group-one"
    }
}

resource "aws_vpc_security_group_egress_rule" "allow-outbound-HTTPS" {
    security_group_id = aws_security_group.security-group-one.id
    cidr_ipv4 = aws_vpc.echo-kilo-test-vpc.cidr_block
    from_port = 443
    ip_protocol = "tcp"
    to_port = 443
}



resource "aws_vpc_security_group_egress_rule" "allow-outbound-HTTP" {
    security_group_id = aws_security_group.security-group-one.id
    cidr_ipv4 = aws_vpc.echo-kilo-test-vpc.cidr_block
    from_port = 80
    ip_protocol = "tcp"
    to_port = 80
    description = "Allow outbound HTTP"
}

resource "aws_vpc_security_group_ingress_rule" "allow-inbound-NFS" {
    security_group_id = aws_security_group.security-group-one.id
    cidr_ipv4 = aws_vpc.echo-kilo-test-vpc.cidr_block
    from_port = 2049
    ip_protocol = "tcp"
    to_port = 2049
    description = "Allow inbound NFS"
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
    
    user_data = <<-EOF
        #!/bin/bash
        curl https://amazon-efs-utils.aws.com/efs-utils-installer.sh | sh -s -- --install
        mkdir -p /mnt/s3-test
        mount -t s3files "${aws_s3files_file_system.terraform-test-s3files.id}:/" /mnt/s3-test
    EOF
    depends_on = [aws_s3files_mount_target.terraform-mount-target-test]
   
    
}
resource "aws_iam_role" "s3-bucket-role" {
    name = "s3-bucket-role"
    assume_role_policy = jsonencode({
        "Version": "2012-10-17",
        "Statement": [
            {
                "Action": "sts:AssumeRole",
                "Principal": {
                    "Service": "elasticfilesystem.amazonaws.com"
                },
                "Effect": "Allow"
            }
        ]
    })
}



resource "aws_iam_policy" "s3-bucket-policy" {
    name = "s3-bucket-policy"
    policy = jsonencode({
      Version = "2012-10-17"
      Statement = [
        {
            Effect = "Allow"
            Action = [
                "s3:ListBucket"
            ]
            Resource = [
                aws_s3_bucket.echo-kilo-test-vpc-new-bucket.arn
            ]
        }, {
            Effect = "Allow"
            Action = [
                "s3:GetObject",
                "s3:PutObject",
                "s3:DeleteObject"
            ]
            Resource = [
                "${aws_s3_bucket.echo-kilo-test-vpc-new-bucket.arn}/*"
            ]

        },

        
        ]
        

      
    })
}

resource "aws_iam_role_policy_attachment" "s3-policy-attachment" {
    role = aws_iam_role.s3-bucket-role.id
    policy_arn = aws_iam_policy.s3-bucket-policy.arn
}





resource "aws_s3_bucket" "echo-kilo-test-vpc-new-bucket" {
    provider = aws.us-east-1
    bucket = "echo-kilo-test-vpc-new-bucket"
    tags = {
        Name = "terraform-test-bucket"
        Environment = "testing"
    }
    
}


resource "aws_s3_bucket_versioning" "echo-kilo-test-vpc-new-bucket-versioning" {
    provider = aws.us-east-1
    bucket = aws_s3_bucket.echo-kilo-test-vpc-new-bucket.id
    versioning_configuration {
        status = "Enabled"
    }
}

resource "aws_s3_object" "test-file" {
    bucket = aws_s3_bucket.echo-kilo-test-vpc-new-bucket.id
    key = "terraform.txt"
    source = "${path.module}/Terraform.txt"
    }




resource "aws_s3files_file_system" "terraform-test-s3files" {
  bucket   = aws_s3_bucket.echo-kilo-test-vpc-new-bucket.arn
  role_arn = aws_iam_role.s3-bucket-role.arn
}

resource "aws_s3files_mount_target" "terraform-mount-target-test" {
  file_system_id = aws_s3files_file_system.terraform-test-s3files.id
  subnet_id = aws_subnet.echo-kilo-test-subnet02.id
}

