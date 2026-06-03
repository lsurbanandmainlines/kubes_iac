output "nodes_info" {
    value = {
        for idx, node in data.proxmox_vm_qemu.kubernetes_nodes :
        var.vm_names[idx] => {
            vm_id       = node.vmid
            name        = node.name
            ip_address  = var.vm_ips[idx]
            status      = node.vm_state
            role        = idx == 0 ? "control-plane" : "worker"
        }
    }
    description = "Information about all Kubernetes nodes"
}

output "cluster_setup_commands" {
    value = {
        ssh_to_control_plane   = "ssh ${var.ssh_username}@{var.vm_ips[@]}"
        get_join_command       = "cat ${path.module}/join-command.txt"
        check_cluster_status   = "ssh ${var.ssh_username}@{var.vm_ips[@]} 'kubectl get nodes'"
        install_network_plugin = "ssh ${var.ssh_username}@{var.vm_ips[@]} 'kubectl apply -f https://raw.githubusercontent.com/projectaclico/calico/v3.27/manifests/calico.yaml'"
    }
}

output "kubeconfig_command" {
    value = "ssh ${var.ssh_username}@{var.vm_ips[@]} 'sudo cat /etc/kubernetes/admin.conf' > kubeconfig.yaml"
    description = "Command to download kubeconfig"
}

