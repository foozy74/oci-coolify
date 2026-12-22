resource "oci_core_vcn" "coolify_vcn" {
  cidr_block     = "10.0.0.0/16"
  compartment_id = var.compartment_ocid
  display_name   = "coolify-vcn"
  dns_label      = "coolifyvcn"
}

resource "oci_core_internet_gateway" "coolify_ig" {
  compartment_id = var.compartment_ocid
  display_name   = "coolify-internet-gateway"
  vcn_id         = oci_core_vcn.coolify_vcn.id
}

resource "oci_core_default_route_table" "coolify_rt" {
  manage_default_resource_id = oci_core_vcn.coolify_vcn.default_route_table_id
  display_name               = "coolify-route-table"

  route_rules {
    destination       = "0.0.0.0/0"
    destination_type  = "CIDR_BLOCK"
    network_entity_id = oci_core_internet_gateway.coolify_ig.id
  }
}

resource "oci_core_security_list" "coolify_sl" {
  compartment_id = var.compartment_ocid
  vcn_id         = oci_core_vcn.coolify_vcn.id
  display_name   = "coolify-security-list"

  egress_security_rules {
    protocol    = "all"
    destination = "0.0.0.0/0"
  }

  # SSH
  ingress_security_rules {
    protocol = "6" # TCP
    source   = "0.0.0.0/0"
    tcp_options {
      min = 22
      max = 22
    }
  }

  # HTTP
  ingress_security_rules {
    protocol = "6"
    source   = "0.0.0.0/0"
    tcp_options {
      min = 80
      max = 80
    }
  }

  # HTTPS
  ingress_security_rules {
    protocol = "6"
    source   = "0.0.0.0/0"
    tcp_options {
      min = 443
      max = 443
    }
  }

  # Coolify UI
  ingress_security_rules {
    protocol = "6"
    source   = "0.0.0.0/0"
    tcp_options {
      min = 8000
      max = 8000
    }
  }

  # Coolify Real-time communications
  ingress_security_rules {
    protocol = "6"
    source   = "0.0.0.0/0"
    tcp_options {
      min = 6001
      max = 6001
    }
  }

  # Coolify Terminal access
  ingress_security_rules {
    protocol = "6"
    source   = "0.0.0.0/0"
    tcp_options {
      min = 6002
      max = 6002
    }
  }
  
  # Allow all ICMP (Optional but helpful)
  ingress_security_rules {
    protocol = "1"
    source   = "0.0.0.0/0"
  }
}

resource "oci_core_subnet" "coolify_subnet" {
  cidr_block        = "10.0.1.0/24"
  display_name      = "coolify-subnet"
  dns_label         = "coolifysub"
  compartment_id    = var.compartment_ocid
  vcn_id            = oci_core_vcn.coolify_vcn.id
  route_table_id     = oci_core_default_route_table.coolify_rt.id
  security_list_ids = [oci_core_security_list.coolify_sl.id]
}
