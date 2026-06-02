data "aws_vpc" "vpc" {
  filter {
    name   = "tag:Name"
    values = ["cmtr-ouv17nh6-vpc"]
  }
}

data "aws_subnet" "subnet1" {
  filter {
    name   = "tag:Name"
    values = ["cmtr-ouv17nh6-public-subnet1"]
  }
}

data "aws_subnet" "subnet2" {
  filter {
    name   = "tag:Name"
    values = ["cmtr-ouv17nh6-public-subnet2"]
  }
}

data "aws_security_group" "ssh" {
  filter {
    name   = "group-name"
    values = ["cmtr-ouv17nh6-sg-ssh"]
  }
}

data "aws_security_group" "http" {
  filter {
    name   = "group-name"
    values = ["cmtr-ouv17nh6-sg-http"]
  }
}

data "aws_security_group" "lb" {
  filter {
    name   = "group-name"
    values = ["cmtr-ouv17nh6-sg-lb"]
  }
}