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
  default = "oci-ai-vm"
}

variable "provisioning_mode" {
  type        = string
  default     = "ai-vm"
  description = "Provisioning profile: 'ai-vm' (AI Agent VM + Ansible) or 'coolify' (legacy PaaS)"

  validation {
    condition     = contains(["ai-vm", "coolify"], var.provisioning_mode)
    error_message = "provisioning_mode must be 'ai-vm' or 'coolify'."
  }
}

variable "instance_shape" {
  type    = string
  default = "VM.Standard.A1.Flex"
}

variable "instance_ocpus" {
  type        = number
  default     = 2
  description = "OCI Always Free limit (since mid-2026): max 2 OCPUs"
}

variable "instance_memory_gb" {
  type        = number
  default     = 12
  description = "OCI Always Free limit (since mid-2026): max 12 GB RAM"
}

# Block Volume Größe (Boot 50 GB + Block 100 GB = 150 GB <= 200 GB Always Free Pool)
variable "docker_volume_size_gb" {
  type        = number
  default     = 100
  description = "Größe der zusätzlichen Disk für Docker/AI-Daten in GB"
}

# LVM Logical Volume Größe (nur für legacy coolify-Skript; init_ai_vm.sh nutzt 100%FREE)
variable "docker_lv_size_gb" {
  type        = number
  default     = 90
  description = "Größe des LVM Logical Volume in GB"
}
