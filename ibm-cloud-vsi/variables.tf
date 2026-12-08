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
  description = "Name of the existing VPC (must be in the same region as var.region)"
  type        = string
}

variable "dept" {
  description = "Department value for the mandatory 'dept' tag"
  type        = string

  validation {
    condition     = length(trimspace(var.dept)) > 0
    error_message = "dept must not be empty."
  }
}

variable "region" {
  description = "IBM Cloud region"
  type        = string
  default     = "us-south"
}

variable "zone" {
  description = "Zone for the subnet and VSI"
  type        = string
  default     = "us-south-1"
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
#  default     = "bx2-4x16"
}

variable "image_name" {
  description = "OS image name. Verify with: ibmcloud is images --visibility public"
  type        = string
  default     = "ibm-ubuntu-22-04-5-minimal-amd64-1"
}
