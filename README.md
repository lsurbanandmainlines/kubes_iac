Instructions for deployment.

# Terraform IaC
# Initialize Terraform
terraform init

# Create terraform.tfvars from example
cp terraform.tfvars.example terraform.tfvars

# Plan the deloyment
terraform plan
terraform plan -out=<string> # This will save the plan to a file to be executed later.

# Apply the terraform plan
terraform apply
or
terraform apply "<planName>"

# Kubernetes
# Check cluster status
cat join-commands.txt # Check the API server address and token to join worker nodes
ssh user@ip "kubectl get nodes"

# Download kubeconfig file to administrater the cluster remotely
terraform output -raw kubeconfig_command | bash

#####ANSIBLE standalone config#########
If you prefer to use only the ansible code, by bypassing the Terraform IaC...
The instructions bellow will:
  - Read the existing VMs
  - Generate an Ansible inventory
  - Install all Kubernetes prerequisites
  - Configure containerd with systemd cgroups
  - Install kubelet, kubeadm and kubectl
  - Initialize the control plane on the first node
  - Join worker nodes to the cluster
  - Install Calico network plugin
  - Output join commands and cluster information

Create a setup-k8s.yaml
---
- name: Setup Kubernetes on existing VMs
  hosts: all
  become: yes
  vars:
    ansible_user: ubuntu
    ansible_ssh_private_key_file: ~/.ssh/id_rsa
    ansible_host_key_checking: false
  tasks:
    - include_tasks: tasks/k8s-setup.yml

# Then execute the playbook against the VM IPs
ansible-playbook -i "ip1, ip2, ip3" setup-k8s.yml

