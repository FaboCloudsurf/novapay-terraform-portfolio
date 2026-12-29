# The hand-made legacy payouts pieces, described exactly as they are in the account today.
# project=novapay comes from the provider's default_tags, so it is not repeated here.

# Read-only lookup of the existing subnet novapay-public-a (owned by the novapay stack),
# so the AZ is taken from AWS and the region is never hard-coded.
data "aws_subnet" "legacy" {
  id = "subnet-█████████████████"
}

resource "aws_security_group" "legacy" {
  name        = "novapay-legacy-sg"
  description = "payouts server (old)"
  vpc_id      = "vpc-█████████████████"

  ingress = []

  egress {
    protocol    = "-1"
    from_port   = 0
    to_port     = 0
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name         = "novapay-legacy-sg"
    "managed-by" = "terraform"
  }
}

resource "aws_instance" "payouts_legacy" {
  ami                    = "ami-█████████████████"
  instance_type          = "t4g.micro"
  subnet_id              = data.aws_subnet.legacy.id
  vpc_security_group_ids = [aws_security_group.legacy.id]
  iam_instance_profile   = "NovaPayStackProfile-legacy"
  # No key pair on the live instance.

  ebs_optimized                        = false
  monitoring                           = false
  hibernation                          = false
  disable_api_termination              = false
  disable_api_stop                     = false
  instance_initiated_shutdown_behavior = "stop"
  source_dest_check                    = true

  # The live instance has user data; it is deliberately not copied into the repo, so Terraform
  # is told to leave it as it is. A public IP is given by the subnet (map on launch) while the
  # server runs; it is not set here because a stopped server reads as having none.
  lifecycle {
    ignore_changes = [user_data, user_data_base64]
  }

  credit_specification {
    cpu_credits = "unlimited"
  }

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 2
    http_protocol_ipv6          = "disabled"
    instance_metadata_tags      = "disabled"
  }

  root_block_device {
    volume_type           = "gp3"
    volume_size           = 8
    iops                  = 3000
    throughput            = 125
    encrypted             = false
    delete_on_termination = true

    tags = {
      Name         = "novapay-payouts-legacy-root"
      "managed-by" = "hand"
      # default_tags do not reach root_block_device tags, so project is set here.
      project = "novapay"
    }
  }

  tags = {
    Name         = "novapay-payouts-legacy"
    "managed-by" = "terraform"
  }
}

resource "aws_ebs_volume" "payouts_data_old" {
  availability_zone    = data.aws_subnet.legacy.availability_zone
  size                 = 30
  type                 = "gp3"
  iops                 = 3000
  throughput           = 125
  encrypted            = false
  multi_attach_enabled = false

  tags = {
    Name         = "novapay-payouts-data-old"
    "managed-by" = "terraform"
  }
}

# Bring the existing hand-made resources under Terraform without rebuilding them.
import {
  to = aws_security_group.legacy
  id = "sg-█████████████████"
}

import {
  to = aws_instance.payouts_legacy
  id = "i-█████████████████"
}

import {
  to = aws_ebs_volume.payouts_data_old
  id = "vol-█████████████████"
}
