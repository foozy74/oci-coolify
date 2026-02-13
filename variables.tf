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
  type        = string
  default     = "eu-frankfurt-1"
  description = "OCI Region"
}

variable "compartment_ocid" {
  type        = string
  description = "OCI Compartment OCID (Root compartment if not specified)"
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
  type        = string
  default     = "VM.Standard.A1.Flex"
  description = "Shape for the instance (ARM A1.Flex for Free Tier)"
}

variable "instance_ocpus" {
  type    = number
  default = 4
}

variable "instance_memory_gb" {
  type    = number
  default = 24
}
