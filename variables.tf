variable "tenancy_ocid" {
  type        = string
  description = "OCI Tenancy OCID"
}

variable "user_ocid" {
  type        = string
  description = "OCI User OCID"
}

variable "fingerprint" {
  type        = string
  description = "OCI API Key Fingerprint"
}

variable "private_key_path" {
  type        = string
  description = "Path to OCI Private Key"
}

variable "region" {
  type    = string
  default = "eu-frankfurt-1"
}

variable "compartment_ocid" {
  type        = string
  description = "OCI Compartment OCID"
}

variable "ssh_public_key_path" {
  type    = string
  default = "~/.ssh/id_rsa.pub"
}

variable "instance_display_name" {
  type    = string
  default = "coolify-vm"
}

variable "instance_shape" {
  type    = string
  default = "VM.Standard.A1.Flex"
}

variable "instance_ocpus" {
  type    = number
  default = 4
}

variable "instance_memory_gb" {
  type    = number
  default = 24
}

# NEU: Block Volume Größe
variable "docker_volume_size_gb" {
  type        = number
  default     = 100
  description = "Größe der zusätzlichen Disk für Docker in GB"
}

# NEU: LVM Logical Volume Größe (etwas kleiner als disk für Reserve)
variable "docker_lv_size_gb" {
  type        = number
  default     = 90
  description = "Größe des LVM Logical Volume in GB"
}
