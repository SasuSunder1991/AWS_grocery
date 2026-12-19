# ==========================================
# GroceryMate - VPC Multi-AZ
# ==========================================

resource "aws_vpc" "main" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "grocerymate-vpc"
  }
}

# ==========================================
# Public Subnetze
# ==========================================

resource "aws_subnet" "public_1" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "eu-central-1a"
  map_public_ip_on_launch = true

  tags = {
    Name = "grocerymate-public-1"
  }
}

resource "aws_subnet" "public_2" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.2.0/24"
  availability_zone       = "eu-central-1b"
  map_public_ip_on_launch = true

  tags = {
    Name = "grocerymate-public-2"
  }
}

# ==========================================
# Internet Gateway
# ==========================================

resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "grocerymate-igw"
  }
}

# ==========================================
# Public Route Table
# ==========================================

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main.id
  }

  tags = {
    Name = "grocerymate-public-rt"
  }
}

# Public Subnet 1 verbinden
resource "aws_route_table_association" "public_1" {
  subnet_id      = aws_subnet.public_1.id
  route_table_id = aws_route_table.public.id
}

# Public Subnet 2 verbinden
resource "aws_route_table_association" "public_2" {
  subnet_id      = aws_subnet.public_2.id
  route_table_id = aws_route_table.public.id
}

# ==========================================
# Private Subnetze für Multi-AZ
# ==========================================

resource "aws_subnet" "private_1" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.3.0/24"
  availability_zone       = "eu-central-1a"
  map_public_ip_on_launch = false

  tags = {
    Name = "grocerymate-private-1"
  }
}

resource "aws_subnet" "private_2" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.4.0/24"
  availability_zone       = "eu-central-1b"
  map_public_ip_on_launch = false

  tags = {
    Name = "grocerymate-private-2"
  }
}

# ==========================================
# Security Group für NAT Instance
# ==========================================

resource "aws_security_group" "nat" {
  name        = "grocerymate-nat-sg"
  description = "Internet access for private EC2 instances"
  vpc_id      = aws_vpc.main.id

  # HTTP aus privaten Subnetzen erlauben
  ingress {
    from_port = 80
    to_port   = 80
    protocol  = "tcp"

    cidr_blocks = [
      aws_subnet.private_1.cidr_block,
      aws_subnet.private_2.cidr_block
    ]
  }

  # HTTPS aus privaten Subnetzen erlauben
  ingress {
    from_port = 443
    to_port   = 443
    protocol  = "tcp"

    cidr_blocks = [
      aws_subnet.private_1.cidr_block,
      aws_subnet.private_2.cidr_block
    ]
  }

  # Ausgehenden HTTP-Verkehr erlauben
  egress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Ausgehenden HTTPS-Verkehr erlauben
  egress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "grocerymate-nat-sg"
  }
}

# ==========================================
# NAT Instance für private EC2-Instances
# ==========================================

resource "aws_instance" "nat" {
  ami                         = data.aws_ami.amazon_linux.id
  instance_type               = "t3.micro"
  subnet_id                   = aws_subnet.public_1.id
  associate_public_ip_address = true
  source_dest_check           = false

  vpc_security_group_ids = [
    aws_security_group.nat.id
  ]

  # EBS-Verschlüsselung
  root_block_device {
    encrypted   = true
    volume_type = "gp3"
  }

  # IMDSv2 erzwingen
  metadata_options {
    http_tokens = "required"
  }

  # NAT automatisch konfigurieren
  user_data = <<-EOF
    #!/bin/bash
    set -e

    dnf install -y iptables-services
    systemctl enable --now iptables

    # IP-Forwarding aktivieren
    echo "net.ipv4.ip_forward=1" > /etc/sysctl.d/99-nat.conf
    sysctl -p /etc/sysctl.d/99-nat.conf

    # Netzwerkschnittstelle ermitteln
    IFACE=$(ip route show default | awk '{print $5; exit}')

    # Forwarding-Regeln konfigurieren
    iptables -P FORWARD DROP
    iptables -F FORWARD

    iptables -A FORWARD -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT

    # Internetzugriff für private Subnetze
    for CIDR in 10.0.3.0/24 10.0.4.0/24; do
      iptables -A FORWARD -s "$CIDR" -p tcp -m multiport --dports 80,443 -j ACCEPT
      iptables -t nat -A POSTROUTING -s "$CIDR" -o "$IFACE" -j MASQUERADE
    done

    # Konfiguration dauerhaft speichern
    service iptables save
  EOF

  depends_on = [
    aws_route_table_association.public_1
  ]

  tags = {
    Name = "grocerymate-nat-instance"
  }
}

# ==========================================
# Private Route Table
# ==========================================

resource "aws_route_table" "private" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block           = "0.0.0.0/0"
    network_interface_id = aws_instance.nat.primary_network_interface_id
  }

  tags = {
    Name = "grocerymate-private-rt"
  }
}

# Private Subnet 1 verbinden
resource "aws_route_table_association" "private_1" {
  subnet_id      = aws_subnet.private_1.id
  route_table_id = aws_route_table.private.id
}

# Private Subnet 2 verbinden
resource "aws_route_table_association" "private_2" {
  subnet_id      = aws_subnet.private_2.id
  route_table_id = aws_route_table.private.id
}