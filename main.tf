# Collect info from existing VMs
data "proxmox_vm_qemu" "kubernetes_nodes" {
    count = length(var.existing_vm_ids)

    target_node = var.target_node
    vmid = var.existing_vm_ids[count.index]
}

# Local variables for Ansible Inventory file
locals {
    nodes = {
        for idx, vm_id in var.var.existing_vm_ids :
        idx => {
            id           = vm_id
            name         = var.var.vm_names[idx]
            ip_address   = var.vm_ips[idx]
            role         = idx == 0 ? "control-plane" : "worker"
        }
    }

    # Generate Ansible inventory
    ansible_inventory = templatefile("${path.module}/ansible/inventory.tpl", {
        nodes = local.nodes
        ssh_user = var.ssh_username
        ansible_ssh_private_key_file = var.ssh_private_key_path
    })
}

# Write Ansible inventory file
resource "local_file" "ansible_inventory" {
    content = local.ansible_inventory
    filename = "${path.module}/ansible/inventory/hosts.ini"

    provisioner "local-exec" {
        command = "mkdir -p ${path.module}/ansible/inventory"
    }
}

# Ansible provisioner for all nodes
resource "ansible_host" "k8s_nodes" {
    count = length(local.nodes)

    name = local.nodes[count.index].name
    groups = ["all", local.nodes[count.index].role]

    variables = {
        ansible_host                 = local.nodes[count.index].ip_address
        ansible_user                 = var.ssh_username
        ansible_ssh_private_key_file = var.ssh_private_key_path
        ansible_ssh_common_args      = "-o StrictHostKeyChecking=no"
        node_role                    = local.nodes[count.index].role
        node_name                    = local.nodes[count.index].name
        node_ip                      = local.nodes[count.index].ip_address
    }
}

# Run Ansible platbook after inventory is created
resource "null_resource" "ansible_provisioner" {
    depends_on = [
        local_file.ansible_inventory,
        ansible_host.k8s_nodes
    ]

    triggers = {
        inventory_hash = filesha256(local_file.ansible_inventory.filename)
        playbook_hash = filesha256("${path.module}/ansible/playbook-k8s-setup.yml")
    }

    provisioner "local-exec" {
        command = <<-EOT
          export ANSIBLE_HOST_KEY_CHECKING=False
          export ANSIBLE_SSH_RETRIES=5
          ansible-playbook \
            -i ${local_file.ansible_inventory.filename} \
            ${path.module}/ansible/playbook-k8s-setup.yml \
            --extra-vars "k8s_version=${var.k8s_version}" \
            --extra-vars "pod_network_cidr=${var.pod_network_cidr}" \
            --extra-vars "service_cidr=${var.service_cidr}"
        EOT
    }
}

# Helper to worker nodes to join the K8s cluster
resource "null_resource" "get_join_command" {
    depends_on = [null_resource.ansible_provisioner]

    triggers = {
        always_run = timestamp()
    }

    provisioner "local-exec" {
        command = <<-EOT
          echo "Waiting for the first node to be ready..."
          sleep 30
          ssh -o StrictHostKeyChecking=no ${var.ssh_username}@${var.vm_ips[0]} \
            "sudo kudeadm token create --print-join-command" > ${path.module}/join-command.txt
          ceho "Join command saved to join-command.txt
        EOT
    }
}

