packer {
  required_plugins {
    qemu = {
      version = "~> 1.1"
      source  = "github.com/hashicorp/qemu"
    }
    ansible = {
      version = "~> 1.1"
      source  = "github.com/hashicorp/ansible"
    }
  }
}

variable "ubuntu_image_url" {
  type    = string
  default = "https://cloud-images.ubuntu.com/noble/current/noble-server-cloudimg-amd64.img"
}

variable "ubuntu_image_checksum" {
  type    = string
  default = "file:https://cloud-images.ubuntu.com/noble/current/SHA256SUMS"
}

# disk_image = true tells the qemu builder: don't install from ISO,
# just take this qcow2 as the starting disk. Much faster than a full install.
source "qemu" "ubuntu" {
  iso_url      = var.ubuntu_image_url
  iso_checksum = var.ubuntu_image_checksum
  disk_image   = true

  disk_size   = "10G"
  format      = "qcow2"
  accelerator = "kvm"
  cpus        = 2
  memory      = 2048
  headless    = true

  # First-boot cloud-init seed: creates the `packer` user so SSH works.
  # Packer attaches this as a CD-ROM labeled `cidata` — cloud-init finds it
  # via the NoCloud datasource and runs user-data once.
  cd_files = ["./cidata/user-data", "./cidata/meta-data"]
  cd_label = "cidata"

  ssh_username     = "packer"
  ssh_password     = "packer"
  ssh_timeout      = "20m"
  shutdown_command = "sudo shutdown -P now"

  output_directory = "output"
  vm_name          = "ubuntu-custom.qcow2"
}

build {
  sources = ["source.qemu.ubuntu"]

  provisioner "ansible" {
    playbook_file = "../ansible/playbook.yml"
    user          = "packer"
    # Force SCP legacy protocol — newer OpenSSH ships SFTP-only by default
    # and Ansible's default file transfer breaks without this.
    extra_arguments = ["--scp-extra-args", "'-O'"]
  }
}
