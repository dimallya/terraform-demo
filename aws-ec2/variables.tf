variable "region" {
  description = "AWS region to deploy into"
  type        = string
  default     = "ap-southeast-2b"
}

variable "instance_type" {
  description = "Free-tier eligible type (t3.micro works in all regions; t2.micro only in older ones)"
  type        = string
  default     = "t3.micro"
}

variable "allowed_ssh_cidr" {
  description = "CIDR allowed to SSH in. Restrict to your IP, e.g. 203.0.113.10/32"
  type        = string
  default     = "0.0.0.0/0"
}

variable "name" {
  description = "Name prefix for resources"
  type        = string
  default     = "free-tier-vm"
}

variable "root_volume_size" {
  description = "Root volume size in GB (free tier allows up to 30)"
  type        = number
  default     = 8
}
