output "instance_public_ip" {
  value = oci_core_instance.coolify_vm.public_ip
}

output "coolify_url" {
  value = "http://${oci_core_instance.coolify_vm.public_ip}:8000"
}
