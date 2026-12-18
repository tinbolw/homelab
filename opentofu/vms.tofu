resource "proxmox_virtual_environment_vm" "test" {
  name      = "test-opentofu"
  node_name = "jitserver"
  vm_id     = 150
  started   = true

  clone {
    vm_id = proxmox_virtual_environment_vm.debian.vm_id
    full  = true
  }

  initialization {
    datastore_id = "local-lvm"
  }
}