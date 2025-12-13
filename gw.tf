
resource "proxmox_lxc" "GW" {
  count        = var.gw_count
  target_node  = lookup(var.secrets, "PROXMOX_HOST", null)
  hostname     = "gw${count.index + 1}"
  #ostemplate   = var.template_name
  ostemplate   = "local:vztmpl/gw_debian12.tar.gz"
  password     = lookup(var.secrets, "PASSWORD_USER", null)
  unprivileged = true
  cores        = 2
  memory       = 1024
  swap         = 1024
  start        = true
  pool         = lookup(var.proxmox_auth_env, "PM_API_ENV_POOL", null)
  onboot       = true
  #protection   = true
  ssh_public_keys = lookup(var.secrets, "SSH_KEYS", null)

  rootfs {
    storage = lookup(var.proxmox_auth_env, "PM_API_STORAGE", null)
    size    = "2G"
  }

  network {
    name   = "${local.internal-nic}"
    bridge = "${local.internal-net}"
    ip     = "${local.internal-net-cidr}.${count.index + 1}/${local.internal-net-size}"
    tag    = "${local.internal-net-vlanid}"
    #mtu    = 9000
    firewall = true
  }

  network {
    name     = "ext"
    bridge   = "vmbr0"
    firewall = false
    hwaddr   = "02:00:00:89:12:8e"
    ip       = "37.59.236.157/32"
    gw       = "217.182.173.254"
  }
}

resource "local_file" "gw_inventory" {
    count = (var.gw_count > 0) ? 1 : 0
    directory_permission = "0644"
    file_permission = "0644"
    filename = "inventory/gw.yml"
    content = templatefile("inventory/template.tmpl", {
        group_name = "gw"
	group_hosts = [
            for ip_cidr in flatten(proxmox_lxc.GW[*].network)[*].ip :
            split("/", trimspace(ip_cidr))[0]
            # Escludiamo l'ip /32
            if length(split("/", trimspace(ip_cidr))) > 1
               && split("/", trimspace(ip_cidr))[1] != "32"
        ]
    })
}

output "gw" {
  value = flatten(proxmox_lxc.GW[*].network)
  #sensitive = false
}
