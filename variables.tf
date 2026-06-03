# Proxmox Connection Vars
variable "proxmox_api_url" {
    type = string
    description = "API URL of PVE"
    default = "https://px80.masters.local:8006/api2/json"
}

variable "proxmox_api_token_id" {
    type = string
    description = "The Proxmox API Token ID"
    sensitive = true
}

variable "proxmox_api_token_secret" {
    type = string
    description = "PVE API SECRET"
    sensitive = true
}

variable "target_node" {
    type = string
    description = "The specific PROXMOX node name to deploy VMs"
    default = "px80.masters.local"
}

variable "storage_pool" {
    type = string
    description = "The Proxmox storage pool where VM disks will be hosted"
    default = "local-lvm"
}

# Kubernetes Configuration
variable "k8s_version" {
    type = string
    description = "Kubernetes version to install"
    default = "1.35"
}

variable "pod_network_cidr" {
    type = string
    description = "Pod network CIDR"
    default = "10.244.0.0/16"
}

variable "service_cidr" {
    type = string
    description = "Service network CIDR"
    default = "10.96.0.0/12"
}

# SSH Configuration
variable "ssh_username" {
    type = string
    description = "SSH username for VMs"
    default = "ubuntu"
}

variable "ssh_private_key_path" {
    type = string
    description = "Path to SSH private key"
    default = "~/.ssh/id_rsa"
}

variable "ssh_public_key" {
    type = string
    description = "SSH public key"
    sensitive = true
    default = ""
}

# Existing VMs (if already created)
variable "existing_vm_ids" {
    type = list(number)
    description = "List of existing VM IDs to provision"
    default = [201, 202, 203, 204]
}

variable "vm_names" {
    type = list(string)
    description = "Names of existing VMs"
    default = ["k8s-node-01", "k8s-node-02", "k8s-node-03", "k8s-node-04"]
}

variable "vm_ips" {
    type = list(string)
    description = "IP addresses of exiting VMs"
    default = ["10.112.1.11", "10.112.1.12", "10.112.1.13", "10.112.1.14"]
}

