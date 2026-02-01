variable "name" {
    description = "EC2 Instance name"
    type = string
}

# variable "ami_id" {
#     description = "AMI ID"
#     type = string
# }

variable "instance_type" {
    description = "Instance Type"
    type = string
}

variable "vpc_id" {
    description = "VPC ID"
    type = string
}

variable "subnet_id" {
    description = "Subnet ID"
    type = string
}

variable "key_name" {
    description = "SSH Key pari name"
    type = string
}

variable "public_key_path" {
    type = string
}
# variable "allowed_ssh_cidr_block" {
#     description = "CIDR block allowed to SSH"
#     type = list(string)
# }

variable "tags" {
    description = "Custom Tags"
    type = map(string)
    default = {
    }
}

variable "ingress_rules" {
    description = "Security group ingress rules"
    type = list(object({
        description = string
        from_port = number
        to_port = number
        protocol = string
        cidr_blocks = list(string)
    }))
}

variable "egress_rules" {
    description = "Security group for egress rules"
    type = list(object(
        {
            description = string
            from_port = number
            to_port = number
            protocol = string
            cidr_blocks = list(string)
        }
    ))
}