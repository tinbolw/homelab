locals {
  nixos_hosts = {
    test-opentofu-nixos = {
      vm_id = 151
      ip    = "192.168.0.201"
    }
    test-opentofu-nginx = {
      vm_id = 152
      ip    = "192.168.0.202"
    }
    test-opentofu-nixos2 = {
      vm_id = 153
      ip    = "192.168.0.203"
    }
  }
}

resource "proxmox_virtual_environment_vm" "nixos" {
  for_each = local.nixos_hosts

  name      = each.key
  node_name = var.pve_node_name
  vm_id     = each.value.vm_id
  started   = true
  on_boot   = false

  clone {
    vm_id = proxmox_virtual_environment_vm.nixos_template.vm_id
    full  = true
  }

  agent {
    enabled = true
  }

  initialization {
    datastore_id = "local-lvm"

    ip_config {
      ipv4 {
        address = "${each.value.ip}/24"
        gateway = "192.168.0.1"
      }
    }

    dns {
      servers = ["10.5.5.2", "1.1.1.1"]
    }
  }
}

output "nixos_addresses" {
  description = "NixOS VM IPs"
  value       = { for name, host in local.nixos_hosts : name => host.ip }
}
