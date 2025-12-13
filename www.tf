
resource "proxmox_lxc" "WWW" {
  count        = var.www_count
  target_node  = lookup(var.secrets, "PROXMOX_HOST", null)
  hostname     = "www${count.index + 1}"
  ostemplate   = var.template_name
  password     = lookup(var.secrets, "PASSWORD_USER", null)
  unprivileged = true
  cores        = 2
  memory       = 1024
  swap         = 1024
  start        = true
  pool         = lookup(var.proxmox_auth_env, "PM_API_ENV_POOL", null)
  #tags         = lower(lookup(var.proxmox_auth_env, "PM_API_ENV_POOL", null))
  onboot       = true
  ssh_public_keys = lookup(var.secrets, "SSH_KEYS", null)
  startup      = "order=8"

  rootfs {
    storage = lookup(var.proxmox_auth_env, "PM_API_STORAGE", null)
    size    = "1G"
  }

  network {
    name   = "${local.internal-nic}"
    bridge = "${local.internal-net}"
    ip     = "${local.internal-net-cidr}.2${count.index + 1}/${local.internal-net-size}"
    gw     = "${local.internal-net-cidr}.1"
    tag    = "${local.internal-net-vlanid}"
    firewall = true
  }
}

resource "local_file" "www_inventory" {
    count = (var.www_count > 0) ? 1 : 0
    directory_permission = "0644"
    file_permission = "0644"
    filename = "inventory/www.yml"
    content = templatefile("inventory/template.tmpl", {
        group_name = "www"
        group_hosts = flatten(proxmox_lxc.WWW[*].network)[*].ip
    })
}

output "www" {
  value = flatten(proxmox_lxc.WWW[*].network)[*].ip
  #sensitive = false
}
