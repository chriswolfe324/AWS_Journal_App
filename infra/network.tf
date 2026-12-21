# VPC that holds the public and private subnets
resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"

  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "journal-vpc"
  }
}

# internet gateway attached to the VPC
resource "aws_internet_gateway" "gateway" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "journal-igw"
  }
}


#------------------------------------------------------
#------------------------------------------------------


# The two private subnets and their route table
resource "aws_subnet" "private_1" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.1.0/24"
  availability_zone = data.aws_availability_zones.available.names[0]

  tags = {
    Name = "journal-private-1"
  }
}

resource "aws_subnet" "private_2" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.2.0/24"
  availability_zone = data.aws_availability_zones.available.names[1]

  tags = {
    Name = "journal-private-2"
  }
}


resource "aws_route_table" "private" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "journal-private-rt"
  }
}

# connect the private route table to private subnet 1
resource "aws_route_table_association" "private_1" {
  subnet_id      = aws_subnet.private_1.id
  route_table_id = aws_route_table.private.id
}

# connect the private route table to private subnet 2
resource "aws_route_table_association" "private_2" {
  subnet_id      = aws_subnet.private_2.id
  route_table_id = aws_route_table.private.id
}


#------------------------------------------------------
#------------------------------------------------------


# The two public subnets and their route table
resource "aws_subnet" "public_1" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.10.0/24"
  availability_zone       = data.aws_availability_zones.available.names[0]
  map_public_ip_on_launch = true #give every server here its own public address

  tags = {
    Name = "journal-public-1"
  }
}

resource "aws_subnet" "public_2" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.20.0/24"
  availability_zone       = data.aws_availability_zones.available.names[1]
  map_public_ip_on_launch = true #give every server here its own public address

  tags = {
    Name = "journal-public-2"
  }
}


resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  route {
    # route outgoing traffic to the VPCs internet gateway
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.gateway.id
  }

  tags = {
    Name = "journal-public-rt"
  }
}

# connect the public route table to public subnet 1
resource "aws_route_table_association" "public_1" {
  subnet_id      = aws_subnet.public_1.id
  route_table_id = aws_route_table.public.id
}

# connect the public route table to public subnet 2
resource "aws_route_table_association" "public_2" {
  subnet_id      = aws_subnet.public_2.id
  route_table_id = aws_route_table.public.id
}


#------------------------------------------------------
#------------------------------------------------------


# VPC endpoint for the S3 bucket
resource "aws_vpc_endpoint" "s3" {
  vpc_id            = aws_vpc.main.id
  service_name      = "com.amazonaws.us-east-2.s3"
  vpc_endpoint_type = "Gateway"
  route_table_ids = [
    # attach the gateway endpoint to both route tables
    aws_route_table.public.id,
    aws_route_table.private.id,
  ]

  tags = {
    Name = "journal-s3-endpoint"
  }
}


#------------------------------------------------------
#------------------------------------------------------


# get the list of availability zones for the subnets
data "aws_availability_zones" "available" {
  state = "available"
}


#------------------------------------------------------
#------------------------------------------------------