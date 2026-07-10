output "controller_public_ip" {
  description = "Public IP of the Ansible controller"
  value       = aws_instance.ansible_controller.public_ip
}

output "worker_public_ips" {
  description = "Public IPs of the Ansible worker nodes"
  value       = aws_instance.ansible_nodes.*.public_ip
}

