locals {
  nixos_image_path = "${path.module}/../build/nixos-image/nixos-template.qcow2"
  nixos_image_drv  = try(jsondecode(file("${path.module}/../build/nixos-image.json"))[0].drvPath, null)
}

resource "terraform_data" "nixos_image" {
  triggers_replace = local.nixos_image_drv

  lifecycle {
    precondition {
      condition     = can(regex("^/nix/store/[^/]+[.]drv$", local.nixos_image_drv))
      error_message = "Run make build-nixos-image to generate valid Nix derivation metadata."
    }
  }
}

resource "proxmox_virtual_environment_file" "nixos_image" {
  node_name    = var.pve_node_name
  datastore_id = "local"
  content_type = "import"

  source_file {
    path      = local.nixos_image_path
    file_name = "nixos-template.qcow2"
  }

  lifecycle {
    replace_triggered_by = [terraform_data.nixos_image]

    precondition {
      condition     = fileexists(local.nixos_image_path)
      error_message = "Run make build-nixos-image before provisioning."
    }
  }
}
