variable "gw_count" {
    default = 0
}

variable "backup_count" {
    default = 0
}

variable "www_count" {
    default = 0
}

variable "batch_count" {
    default = 0
}

variable "sql_count" {
    default = 0
}


variable "template_name" {
    #default = "debian-11-standard_11.7-1_amd64.tar.zst"
    #default = "local:vztmpl/debian-11-standard_11.7-1_amd64.tar.zst"
    default = "local:vztmpl/debian-12-standard_12.2-1_amd64.tar.zst"
}

locals {
    internal-net = "vmbr1"
    internal-nic = "eth0"
    internal-net-cidr = "10.10.10"
    internal-net-size = "24"
    internal-net-vlanid = "200"
}
