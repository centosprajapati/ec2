# data "aws_key_pair" "existing" {
#   key_name = var.key_name

#   # This makes the data source potentially return an error,
#   # which we will handle with the try function.
#   # This block ensures only one result is returned.
#   filter {
#     name   = "key-name"
#     values = [var.key_name]
#   }
# }

data "aws_ami" "ubuntu" {
  most_recent = true

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  owners = ["099720109477"] # Canonical
}

resource "aws_key_pair" "ec2_key_pair" {
   # count = try(data.aws_key_pair.existing.id,"") == "" ? 1: 0
  key_name   = var.key_name
  public_key = file(var.public_key_path)

}

resource "aws_security_group" "allow_web_sg_new" {
  name = "allow-web-sg"
  description = "allow-web-sg"
  vpc_id = var.vpc_id

  #Dynamic inline block for SG ingress and egress rules
  # dynamic "ingress" {
  #   for_each = var.ingress_rules
  #   content {
  #     description = ingress.value.description
  #     from_port = ingress.value.from_port
  #     to_port = ingress.value.to_port
  #     protocol = ingress.value.protocol
  #     cidr_blocks = ingress.value.cidr_blocks
  #   }
  # }

  # dynamic "egress" {
  #   for_each = var.egress_rules
  #   content {
  #     description = egress.value.description
  #     from_port = egress.value.from_port
  #     to_port = egress.value.to_port
  #     protocol = egress.value.protocol
  #     cidr_blocks = egress.value.cidr_blocks
  #   }
  # }

}

  #Security group rule resource best practice 
 
resource "aws_security_group_rule" "ingress" {
  for_each = {
    for idx, rule in var.ingress_rules: idx => rule
  }
  type = "ingress"
  security_group_id = aws_security_group.allow_web_sg_new.id
  description = each.value.description
  from_port = each.value.from_port
  to_port = each.value.to_port
  protocol = each.value.protocol
  cidr_blocks = each.value.cidr_blocks

}

resource "aws_security_group_rule" "egress" {
  for_each = {
    for idx, rule in var.egress_rules: idx => rule
  }
  type = "egress"
  security_group_id = aws_security_group.allow_web_sg_new.id
  description = each.value.description
  from_port = each.value.from_port
  to_port = each.value.to_port
  protocol = each.value.protocol
  cidr_blocks = each.value.cidr_blocks
}

resource "aws_instance" "this" {
    ami = data.aws_ami.ubuntu.id
    instance_type = var.instance_type
    subnet_id = var.subnet_id
    key_name = var.key_name
    vpc_security_group_ids = [aws_security_group.allow_web_sg_new.id]
    associate_public_ip_address = true

    tags = merge(var.tags, {
        Name = var.name
    })


}

moved {
  from = aws_security_group.allow_web_sg
  to = aws_security_group.allow_web_sg_new
}
