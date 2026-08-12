output "vpc_id" {
  value = aws_vpc.poc.id
}

output "subnet_id" {
  value = aws_subnet.poc.id
}

output "security_group_id" {
  value = aws_security_group.poc.id
}

output "ec2_public_ip" {
  description = "Public IP address of the EC2 instance"
  value       = aws_instance.poc.public_ip
}