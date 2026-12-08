terraform {
  required_version = ">= 1.3"
  required_providers {
    ibm = {
      source  = "IBM-Cloud/ibm"
      version = ">= 1.60.0"
    }
    tls = {
      source  = "hashicorp/tls"
      version = ">= 4.0.0"
    }
    local = {
      source  = "hashicorp/local"
      version = ">= 2.4.0"
    }
  }
}

############################
# Variables
############################
variable "ibmcloud_api_key" {
  description = "IBM Cloud API key"
  type        = string
  sensitive   = true
}

variable "resource_group_name" {
  description = "Name of the existing resource group"
  type        = string
}

variable "vpc_name" {
  description = "Name of the existing VPC"
  type        = string
}

variable "region" {
  type    = string
  default = "us-east"
}

variable "zone" {
  type    = string
  default = "us-east-1"
}

variable "vsi_name" {
  type    = string
  default = "demo-vm"
}

# Smallest-footprint compute profile: 2 vCPU / 4 GB RAM
variable "profile" {
  type    = string
  default = "cx2-2x4"
}

# Verify with: ibmcloud is images --visibility public
variable "image_name" {
  type    = string
  default = "ibm-ubuntu-22-04-5-minimal-amd64-1"
}

############################
# Provider
############################
provider "ibm" {
  ibmcloud_api_key = var.ibmcloud_api_key
  region           = var.region
}

############################
# Existing resources
############################
data "ibm_resource_group" "rg" {
  name = var.resource_group_name
}

data "ibm_is_vpc" "vpc" {
  name = var.vpc_name
}

data "ibm_is_image" "image" {
  name = var.image_name
}

############################
# Subnet (inside existing VPC)
############################
resource "ibm_is_subnet" "subnet" {
  name                     = "${var.vsi_name}-subnet"
  vpc                      = data.ibm_is_vpc.vpc.id
  zone                     = var.zone
  total_ipv4_address_count = 16
  resource_group           = data.ibm_resource_group.rg.id
}

############################
# SSH key
############################
resource "tls_private_key" "ssh" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "ibm_is_ssh_key" "key" {
  name           = "${var.vsi_name}-key"
  public_key     = tls_private_key.ssh.public_key_openssh
  resource_group = data.ibm_resource_group.rg.id
}

resource "local_file" "private_key" {
  content         = tls_private_key.ssh.private_key_pem
  filename        = "${path.module}/${var.vsi_name}-key.pem"
  file_permission = "0600"
}

############################
# Security group
############################
resource "ibm_is_security_group" "sg" {
  name           = "${var.vsi_name}-sg"
  vpc            = data.ibm_is_vpc.vpc.id
  resource_group = data.ibm_resource_group.rg.id
}

# Inbound SSH (22) from anywhere
resource "ibm_is_security_group_rule" "inbound_ssh" {
  group     = ibm_is_security_group.sg.id
  direction = "inbound"
  remote    = "0.0.0.0/0"

  tcp {
    port_min = 22
    port_max = 22
  }
}

# Outbound HTTP (80)
resource "ibm_is_security_group_rule" "outbound_http" {
  group     = ibm_is_security_group.sg.id
  direction = "outbound"
  remote    = "0.0.0.0/0"

  tcp {
    port_min = 80
    port_max = 80
  }
}

############################
# Virtual Server Instance
############################
resource "ibm_is_instance" "vsi" {
  name           = var.vsi_name
  vpc            = data.ibm_is_vpc.vpc.id
  zone           = var.zone
  profile        = var.profile
  image          = data.ibm_is_image.image.id
  keys           = [ibm_is_ssh_key.key.id]
  resource_group = data.ibm_resource_group.rg.id

  primary_network_interface {
    subnet          = ibm_is_subnet.subnet.id
    security_groups = [ibm_is_security_group.sg.id]
  }

  boot_volume {
    name = "${var.vsi_name}-boot"
  }
}

# Public IP so SSH from the internet is actually reachable
resource "ibm_is_floating_ip" "fip" {
  name           = "${var.vsi_name}-fip"
  target         = ibm_is_instance.vsi.primary_network_interface[0].id
  resource_group = data.ibm_resource_group.rg.id
}

############################
# Outputs
############################
output "floating_ip" {
  value = ibm_is_floating_ip.fip.address
}

output "ssh_command" {
  value = "ssh -i ${var.vsi_name}-key.pem ubuntu@${ibm_is_floating_ip.fip.address}"
}
