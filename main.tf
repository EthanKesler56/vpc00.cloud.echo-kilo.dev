provider "aws" {
     region = "us-east-1"
 }

resource "aws_vpc" "echo-kilo-test-vpc" {
    cidr_block = "172.16.0.0/22"
    
}

resource "aws_subnet" "echo-kilo-test-subnet" {
    vpc_id = aws_vpc.echo-kilo-test-vpc.id
    cidr_block = "172.16.0.0/24"

}


resource "aws_instance" "test" {
    instance_type = "t2.micro"
    ami = "ami-0bdc7d025135d7b49"
    subnet_id = aws_subnet.echo-kilo-test-subnet.id
    tags = {
        Name = "TestInstance"
    }
    
    
}