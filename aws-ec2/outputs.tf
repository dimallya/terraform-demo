output "public_ip" {
  description = "Public IP of the instance"
  value       = aws_instance.vm.public_ip
}

output "ssh_command" {
  description = "Command to connect (save the private key to a file first)"
  value       = "ssh -i ${var.name}-key.pem ec2-user@${aws_instance.vm.public_ip}"
}

output "private_key_pem" {
  description = "Private SSH key for the instance"
  value       = tls_private_key.ssh.private_key_pem
  sensitive   = true
}
