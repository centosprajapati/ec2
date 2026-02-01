output "instance_id" {
    description = "instance ID"
    value = aws_instance.this.id
}

output "security_group_id" {
    description = "SG ID"
    value = aws_security_group.allow_web_sg_new.id
}

