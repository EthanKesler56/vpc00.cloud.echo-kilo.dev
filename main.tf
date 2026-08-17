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
  
resource "aws_iam_policy" "test-policy" {
    name = "Test-SSM-Policy"
    path = "/"
    description = "Test Policy with Terraform!"
    policy = jsondecode(
        {
    "Version": "2012-10-17",
    "Statement": [
        {
            "Effect": "Allow",
            "Action": [
                "ssm:DescribeAssociation",
                "ssm:GetDeployablePatchSnapshotForInstance",
                "ssm:GetDocument",
                "ssm:DescribeDocument",
                "ssm:GetManifest",
                "ssm:GetParameter",
                "ssm:GetParameters",
                "ssm:ListAssociations",
                "ssm:ListInstanceAssociations",
                "ssm:PutInventory",
                "ssm:PutComplianceItems",
                "ssm:PutConfigurePackageResult",
                "ssm:UpdateAssociationStatus",
                "ssm:UpdateInstanceAssociationStatus",
                "ssm:UpdateInstanceInformation"
            ],
            "Resource": "*"
        },
        {
            "Effect": "Allow",
            "Action": [
                "ssmmessages:CreateControlChannel",
                "ssmmessages:CreateDataChannel",
                "ssmmessages:OpenControlChannel",
                "ssmmessages:OpenDataChannel"
            ],
            "Resource": "*"
        },
        {
            "Effect": "Allow",
            "Action": [
                "ec2messages:AcknowledgeMessage",
                "ec2messages:DeleteMessage",
                "ec2messages:FailMessage",
                "ec2messages:GetEndpoint",
                "ec2messages:GetMessages",
                "ec2messages:SendReply"
            ],
            "Resource": "*"
        }
    ]
}
   )

}

resource "aws_iam_role" "role" {
    name = "Test-Role-Terraform"
    assume_role_policy = aws_iam_policy.test-policy.policy
}







resource "aws_instance" "backup-test-server" {
    instance_type = "t2.micro"
    ami = "ami-0bdc7d025135d7b49"
    subnet_id = aws_subnet.echo-kilo-test-subnet.id
    tags = {
        Name = "backup-test-server"
        Operating_System = "Ubuntu_Server_24.04"
    }
   
    
}

