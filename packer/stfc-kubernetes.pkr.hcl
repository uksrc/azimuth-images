#####
# General variables
#####

variable "source_image_name" {
  type = string
}

variable "image_name" {
  type = string
}

variable "network" {
  type = string
}

variable "floating_ip" {
  type = string
}

variable "flavor" {
  type = string
}

variable "security_groups" {
  type = list(string)
}

variable "volume_type" {
  type = string
}

variable "volume_size" {
  type    = number
  default = 10
}

variable "disk_format" {
  type    = string
  default = "qcow2"
}

variable "ssh_username" {
  type = string
}

variable "distro_name" {
  type = string
}

variable "hw_architecture" {
  type = string
}

variable "os_distro" {
  type = string
}

variable "os_version" {
  type = string
}

variable "skip_create_image" {
  type    = bool
  default = false
}

#####
# Build
#####

source "openstack" "stfc-kubernetes" {
  skip_create_image = var.skip_create_image

  image_name        = var.image_name
  image_visibility  = "community"
  image_disk_format = var.disk_format

  source_image_name = var.source_image_name
  flavor            = var.flavor
  networks          = [var.network]
  security_groups   = var.security_groups
  floating_ip       = var.floating_ip

  metadata = {
    hw_machine_type           = "q35"
    hw_architecture           = "x86_64"
    hw_vif_multiqueue_enabled = true
    hw_firmware_type          = "uefi"
    os_type                   = "linux"
    hw_disk_bus               = "virtio"
  }

  use_blockstorage_volume = true
  volume_type             = var.volume_type
  volume_size             = var.volume_size

  communicator = "ssh"
  ssh_username = var.ssh_username
}

build {
  source "source.openstack.stfc-kubernetes" {}

  provisioner "ansible" {
    galaxy_file   = "${path.root}/../requirements.yml"
    playbook_file = "${path.root}/../ansible/stfc-kubernetes.yml"
    use_proxy     = false
    extra_arguments = [
      "-v",
    ]
  }
}
