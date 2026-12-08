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
  description = "IBM Cloud region"
  type        = string
  default     = "us-east"
}

variable "zone" {
  description = "Zone for the subnet and VSI"
  type        = string
  default     = "us-east-1"
}

variable "vsi_name" {
  description = "Name of the virtual server instance"
  type        = string
  default     = "demo-vm"
}

variable "profile" {
  description = "Instance profile (cx2-2x4 = 2 vCPU, 4 GB RAM)"
  type        = string
  default     = "cx2-2x4"
}

variable "image_name" {
  description = "OS image name. Verify with: ibmcloud is images --visibility public"
  type        = string
  default     = "ibm-ubuntu-22-04-5-minimal-amd64-1"
}
