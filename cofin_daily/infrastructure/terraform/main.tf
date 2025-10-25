# CoFin Daily - Terraform Configuration
# Oracle Cloud Infrastructure Setup

terraform {
  required_version = ">= 1.5.0"
  
  required_providers {
    oci = {
      source  = "oracle/oci"
      version = "~> 5.0"
    }
  }
  
  # Uncomment to use remote state (recommended for production)
  # backend "s3" {
  #   bucket = "cofin_daily-terraform-state"
  #   key    = "prod/terraform.tfstate"
  #   region = "us-east-1"
  # }
}

# Oracle Cloud Provider Configuration
provider "oci" {
  tenancy_ocid     = var.tenancy_ocid
  user_ocid        = var.user_ocid
  fingerprint      = var.fingerprint
  private_key_path = var.private_key_path
  region           = var.region
}

# Get availability domains
data "oci_identity_availability_domains" "ads" {
  compartment_id = var.tenancy_ocid
}

# Create VCN (Virtual Cloud Network)
resource "oci_core_vcn" "cofin_daily_vcn" {
  cidr_block     = "10.0.0.0/16"
  compartment_id = var.compartment_id
  display_name   = "cofin_daily-vcn"
  dns_label      = "cofin_daily"
  
  freeform_tags = {
    "Project"     = "CoFin Daily"
    "Environment" = var.environment
    "ManagedBy"   = "Terraform"
  }
}

# Create Internet Gateway
resource "oci_core_internet_gateway" "cofin_daily_ig" {
  compartment_id = var.compartment_id
  vcn_id         = oci_core_vcn.cofin_daily_vcn.id
  display_name   = "cofin_daily-internet-gateway"
  enabled        = true
}

# Create Route Table
resource "oci_core_route_table" "cofin_daily_route_table" {
  compartment_id = var.compartment_id
  vcn_id         = oci_core_vcn.cofin_daily_vcn.id
  display_name   = "cofin_daily-route-table"
  
  route_rules {
    destination       = "0.0.0.0/0"
    network_entity_id = oci_core_internet_gateway.cofin_daily_ig.id
  }
}

# Create Security List
resource "oci_core_security_list" "cofin_daily_security_list" {
  compartment_id = var.compartment_id
  vcn_id         = oci_core_vcn.cofin_daily_vcn.id
  display_name   = "cofin_daily-security-list"
  
  # Egress - Allow all outbound
  egress_security_rules {
    destination = "0.0.0.0/0"
    protocol    = "all"
    stateless   = false
  }
  
  # Ingress - SSH
  ingress_security_rules {
    protocol    = "6" # TCP
    source      = "0.0.0.0/0"
    stateless   = false
    description = "SSH access"
    
    tcp_options {
      min = 22
      max = 22
    }
  }
  
  # Ingress - HTTP
  ingress_security_rules {
    protocol    = "6" # TCP
    source      = "0.0.0.0/0"
    stateless   = false
    description = "HTTP access"
    
    tcp_options {
      min = 80
      max = 80
    }
  }
  
  # Ingress - HTTPS
  ingress_security_rules {
    protocol    = "6" # TCP
    source      = "0.0.0.0/0"
    stateless   = false
    description = "HTTPS access"
    
    tcp_options {
      min = 443
      max = 443
    }
  }
  
  # Ingress - Kubernetes API
  ingress_security_rules {
    protocol    = "6" # TCP
    source      = "0.0.0.0/0"
    stateless   = false
    description = "Kubernetes API"
    
    tcp_options {
      min = 6443
      max = 6443
    }
  }
  
  # Ingress - NodePort range
  ingress_security_rules {
    protocol    = "6" # TCP
    source      = "0.0.0.0/0"
    stateless   = false
    description = "Kubernetes NodePort range"
    
    tcp_options {
      min = 30000
      max = 32767
    }
  }
  
  # Ingress - ICMP (ping)
  ingress_security_rules {
    protocol    = "1" # ICMP
    source      = "0.0.0.0/0"
    stateless   = false
    description = "ICMP (ping)"
  }
}

# Create Subnet
resource "oci_core_subnet" "cofin_daily_subnet" {
  cidr_block        = "10.0.1.0/24"
  compartment_id    = var.compartment_id
  vcn_id            = oci_core_vcn.cofin_daily_vcn.id
  display_name      = "cofin_daily-subnet"
  dns_label         = "cofin_dailysub"
  route_table_id    = oci_core_route_table.cofin_daily_route_table.id
  security_list_ids = [oci_core_security_list.cofin_daily_security_list.id]
  
  prohibit_public_ip_on_vnic = false
}

# Get the latest Ubuntu image
data "oci_core_images" "ubuntu_images" {
  compartment_id           = var.compartment_id
  operating_system         = "Canonical Ubuntu"
  operating_system_version = "22.04"
  shape                    = "VM.Standard.A1.Flex"
  sort_by                  = "TIMECREATED"
  sort_order               = "DESC"
}

# Create Compute Instance (Ampere ARM)
resource "oci_core_instance" "cofin_daily_instance" {
  availability_domain = data.oci_identity_availability_domains.ads.availability_domains[0].name
  compartment_id      = var.compartment_id
  display_name        = "cofin_daily-k3s-server"
  shape               = "VM.Standard.A1.Flex"
  
  # ARM Ampere - 4 OCPUs, 24GB RAM (FREE TIER)
  shape_config {
    ocpus         = 4
    memory_in_gbs = 24
  }
  
  create_vnic_details {
    subnet_id        = oci_core_subnet.cofin_daily_subnet.id
    display_name     = "cofin_daily-vnic"
    assign_public_ip = true
    hostname_label   = "cofin_daily"
  }
  
  source_details {
    source_type = "image"
    source_id   = data.oci_core_images.ubuntu_images.images[0].id
    boot_volume_size_in_gbs = 200 # Free tier allows up to 200GB
  }
  
  metadata = {
    ssh_authorized_keys = file(var.ssh_public_key_path)
    user_data = base64encode(templatefile("${path.module}/cloud-init.yaml", {
      k3s_version = var.k3s_version
    }))
  }
  
  freeform_tags = {
    "Project"     = "CoFin Daily"
    "Environment" = var.environment
    "ManagedBy"   = "Terraform"
    "Role"        = "Kubernetes-Master"
  }
  
  # Prevent accidental deletion
  lifecycle {
    ignore_changes = [
      source_details[0].source_id,
    ]
  }
}

# Create Block Volume for Data Persistence
resource "oci_core_volume" "cofin_daily_data_volume" {
  availability_domain = data.oci_identity_availability_domains.ads.availability_domains[0].name
  compartment_id      = var.compartment_id
  display_name        = "cofin_daily-data-volume"
  size_in_gbs         = 100
  
  freeform_tags = {
    "Project"     = "CoFin Daily"
    "Environment" = var.environment
    "ManagedBy"   = "Terraform"
  }
}

# Attach Block Volume
resource "oci_core_volume_attachment" "cofin_daily_volume_attachment" {
  attachment_type = "paravirtualized"
  instance_id     = oci_core_instance.cofin_daily_instance.id
  volume_id       = oci_core_volume.cofin_daily_data_volume.id
  device          = "/dev/oracleoci/oraclevdb"
}

# Reserve Public IP
resource "oci_core_public_ip" "cofin_daily_reserved_ip" {
  compartment_id = var.compartment_id
  display_name   = "cofin_daily-reserved-ip"
  lifetime       = "RESERVED"
  
  freeform_tags = {
    "Project"     = "CoFin Daily"
    "Environment" = var.environment
    "ManagedBy"   = "Terraform"
  }
}
