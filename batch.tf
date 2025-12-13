
resource "proxmox_lxc" "BATCH" {
  count        = var.batch_count
  target_node  = lookup(var.secrets, "PROXMOX_HOST", null)
  hostname     = "batch${count.index + 1}"
  ostemplate   = var.template_name
  password     = lookup(var.secrets, "PASSWORD_USER", null)
  unprivileged = true
  cores        = 2
  memory       = 1024
  swap         = 1024
  start        = true
  pool         = lookup(var.proxmox_auth_env, "PM_API_ENV_POOL", null)
  #tags         = "${lower(var.environment_pool)}"
  onboot       = true
  ssh_public_keys = lookup(var.secrets, "SSH_KEYS", null)
  startup      = "order=13"

  rootfs {
    storage = lookup(var.proxmox_auth_env, "PM_API_STORAGE", null)
    size    = "3G"
  }

  network {
    name   = "${local.internal-nic}"
    bridge = "${local.internal-net}"
    ip     = "${local.internal-net-cidr}.9${count.index + 1}/${local.internal-net-size}"
    gw     = "${local.internal-net-cidr}.1"
    tag    = "${local.internal-net-vlanid}"
    firewall = true
  }
}

resource "local_file" "batch_inventory" {
    count = (var.batch_count > 0) ? 1 : 0
    directory_permission = "0644"
    file_permission = "0644"
    filename = "inventory/batch.yml"
    content = templatefile("inventory/template.tmpl", {
        group_name = "batch"
        group_hosts = flatten(proxmox_lxc.BATCH[*].network)[*].ip
    })
}

output "batch" {
  value = flatten(proxmox_lxc.BATCH[*].network)[*].ip
  #sensitive = false
}
