output "instance_public_ip" {
  value = oci_core_instance.coolify_vm.public_ip
}

output "ssh_command" {
  value = "ssh -o IdentitiesOnly=yes -i ~/.ssh/id_rsa ubuntu@${oci_core_instance.coolify_vm.public_ip}"
}

output "ansible_command" {
  value = "ansible-playbook -i '${oci_core_instance.coolify_vm.public_ip},' -u ubuntu ansible/ai-agent-vm.yml"
}

output "coolify_url" {
  value = var.provisioning_mode == "coolify" ? "http://${oci_core_instance.coolify_vm.public_ip}:8000" : null
}

output "docker_volume_id" {
  value = oci_core_volume.docker_volume.id
}

output "docker_volume_size" {
  value = "${var.docker_volume_size_gb}GB"
}
