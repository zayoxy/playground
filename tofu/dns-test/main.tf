terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 4.2.0"
    }
    dns = {
      source  = "opentofu/dns"
      version = "3.6.2"
    }
  }
}

provider "docker" {}

resource "docker_image" "bind9" {
  name         = "ubuntu/bind9:latest"
  keep_locally = true
}

resource "docker_volume" "bind_data" {
  name = "dns-test_bind-data"

  lifecycle {
    # Preserve metadata on the volume imported from Compose.
    ignore_changes = [labels]
  }
}

resource "docker_container" "bind9" {
  name  = "dns-test-bind9"
  image = docker_image.bind9.image_id
  wait  = true

  ports {
    internal = 53
    external = 1053
    ip       = "127.0.0.1"
    protocol = "udp"
  }

  ports {
    internal = 53
    external = 1053
    ip       = "127.0.0.1"
    protocol = "tcp"
  }

  volumes {
    host_path      = abspath("${path.module}/bind/named.conf")
    container_path = "/etc/bind/named.conf"
    read_only      = true
  }

  volumes {
    host_path      = abspath("${path.module}/bind/db.example.com")
    container_path = "/etc/bind/db.example.com.seed"
    read_only      = true
  }

  volumes {
    volume_name    = docker_volume.bind_data.name
    container_path = "/var/lib/bind"
  }

  entrypoint = ["/bin/sh", "-ec"]
  upload {
    file        = "/etc/bind/named.conf.key"
    permissions = "0600"
    content = templatefile("${path.module}/bind/named.conf.key.tftpl", {
      secret = var.dns_update_key_secret
    })
  }

  command = [<<-EOT
    if [ ! -f /var/lib/bind/db.example.com ]; then
      cp /etc/bind/db.example.com.seed /var/lib/bind/db.example.com
    fi
    chown -R bind:bind /var/lib/bind
    chown bind:bind /etc/bind/named.conf.key
    exec named -g -u bind -c /etc/bind/named.conf
  EOT
  ]

  healthcheck {
    test     = ["CMD", "rndc", "zonestatus", "example.com"]
    interval = "2s"
    timeout  = "2s"
    retries  = 15
  }
}

provider "dns" {
  update {
    server        = "127.0.0.1"
    port          = 1053
    key_name      = "opentofu."
    key_algorithm = "hmac-sha256"
    key_secret    = var.dns_update_key_secret
  }
}

resource "dns_a_record_set" "www" {
  depends_on = [docker_container.bind9]

  name      = "www"
  addresses = ["192.168.1.115"]
  zone      = var.dns_master_zone
}

resource "dns_a_record_set" "cloudflare_dns" {
  depends_on = [docker_container.bind9]

  name      = "cloudflare-dns"
  addresses = ["1.1.1.1"]
  zone      = var.dns_master_zone
}
