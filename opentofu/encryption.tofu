variable "state_passphrase" {
  description = "Passphrase used to encrypt OpenTofu state and plans"
  type        = string
  sensitive   = true
}

terraform {
  encryption {
    key_provider "pbkdf2" "homelab" {
      passphrase = var.state_passphrase
    }

    method "aes_gcm" "homelab" {
      keys = key_provider.pbkdf2.homelab
    }

    state {
      method   = method.aes_gcm.homelab
      enforced = true
    }

    plan {
      method   = method.aes_gcm.homelab
      enforced = true
    }
  }
}