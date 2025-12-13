variable proxmox_auth_env {default={}}
variable secrets {default={}}

terraform {
  required_providers {
    proxmox = {
      source  = "Telmate/proxmox"
      version = "2.9.11"
    }
  }
}

provider "proxmox" {
  pm_api_url          = lookup(var.proxmox_auth_env, "PM_API_URL", null)
  pm_api_token_id     = lookup(var.proxmox_auth_env, "PM_API_TOKEN_ID", null)
  pm_api_token_secret = lookup(var.proxmox_auth_env, "PM_API_TOKEN_SECRET", null)
  pm_tls_insecure     = true
}

