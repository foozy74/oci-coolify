# Block Volume erstellen
resource "oci_core_volume" "docker_volume" {
  compartment_id      = var.compartment_ocid
  availability_domain = data.oci_identity_availability_domains.ads.availability_domains[0].name
  display_name        = "coolify-docker-volume"
  size_in_gbs         = var.docker_volume_size_gb

  freeform_tags = {
    "purpose" = "docker-data"
  }
}

# Volume an die Instanz anhängen
resource "oci_core_volume_attachment" "docker_volume_attachment" {
  attachment_type = "paravirtualized"
  instance_id     = oci_core_instance.coolify_vm.id
  volume_id       = oci_core_volume.docker_volume.id
  display_name    = "coolify-docker-attachment"

  # Wichtig: Device Name festlegen
  device = "/dev/oracleoci/oraclevdb"
}
