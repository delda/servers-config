
resource "proxmox_lxc" "BACKUP" {
  count        = var.backup_count
  target_node  = lookup(var.secrets, "PROXMOX_HOST", null)
  hostname     = "backup${count.index + 1}"
  ostemplate   = var.template_name
  password     = lookup(var.secrets, "PASSWORD_USER", null)
  unprivileged = true
  cores        = 2
  memory       = 1024
  swap         = 1024
  start        = true
  pool         = lookup(var.proxmox_auth_env, "PM_API_ENV_POOL", null)
  ssh_public_keys = lookup(var.secrets, "SSH_KEYS", null)

  rootfs {
    storage = lookup(var.proxmox_auth_env, "PM_API_STORAGE", null)
    size    = "3G"
  }

  // Storage Backed Mount Point
  mountpoint {
    key     = "0"
    slot    = 0
    storage = lookup(var.proxmox_auth_env, "PM_API_STORAGE", null)
    mp      = "/data/"
    size    = "50G"
  }

  network {
    name   = "${local.internal-nic}"
    bridge = "${local.internal-net}"
    ip     = "${local.internal-net-cidr}.4${count.index + 1}/${local.internal-net-size}"
    gw     = "${local.internal-net-cidr}.1"
    tag    = "${local.internal-net-vlanid}"
    firewall = true
  }
}

resource "local_file" "backup_inventory" {
    count = (var.backup_count > 0) ? 1 : 0
    directory_permission = "0644"
    file_permission = "0644"
    filename = "inventory/backup.yml"
    content = templatefile("inventory/template.tmpl", {
        group_name = "backup"
        group_hosts = flatten(proxmox_lxc.BACKUP[*].network)[*].ip
    })
}

output "backup" {
  value = flatten(proxmox_lxc.BACKUP[*].network)[*].ip
  #sensitive = false
}
