variable "ami_id" {
  description = "AMI ID for the Ansible controller and worker nodes"
  type        = string
  default     = "ami-0b6d9d3d33ba97d99"   # Ubuntu AMI in ap-south-1
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "key_name" {
  description = "AWS key pair name"
  type        = string
  default     = "master"
}

variable "server_count" {
  description = "Number of Ansible worker nodes"
  type        = number
  default     = 2
}

