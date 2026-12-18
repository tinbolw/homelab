locals {
  host_groups = {
    for name, vm in local.debian-vms : name => concat(["debian"], try(vm.groups, []))
  }
  ansible_groups = toset(flatten(values(local.host_groups)))
}

resource "local_file" "ansible_inventory" {
  filename        = "${path.module}/../ansible/inventory.yml"
  file_permission = "0644"

  content = yamlencode({
    all = {
      hosts = {
        for name, vm in local.debian-vms : name => {
          ansible_host = vm.ip
          ansible_user = var.debian_username
        }
      }
      children = {
        for group in local.ansible_groups : group => {
          hosts = {
            for name, groups in local.host_groups : name => {} if contains(groups, group)
          }
        }
      }
    }
  })
}
