output "instance_public_ip" {
  value = oci_core_instance.coolify_vm.public_ip
}

output "coolify_url" {
  value = "http://${oci_core_instance.coolify_vm.public_ip}:8000"
}

output "docker_volume_id" {
  value = oci_core_volume.docker_volume.id
}

output "docker_volume_size" {
  value = "${var.docker_volume_size_gb}GB"
}
