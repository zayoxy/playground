# Local BIND9 + OpenTofu

For a fresh checkout, copy `terraform.tfvars.example` to `terraform.tfvars`
and replace the placeholder with the output of `openssl rand -base64 32`.
The current local variables file is already configured.

```sh
tofu init
tofu apply
dig @127.0.0.1 -p 1053 www.example.com A +short
```

The query should return `192.168.1.115`. This is the record's target;
OpenTofu connects to BIND9 at `127.0.0.1:1053` using the matching local
development TSIG key from the sensitive `dns_update_key_secret` variable.
OpenTofu renders `bind/named.conf.key.tftpl` into `/etc/bind/named.conf.key`
inside the container, readable only by the BIND user. `named.conf` includes
that file, so the secret has a single source.

`terraform.tfvars` is ignored by Git. Alternatively, supply
`TF_VAR_dns_update_key_secret` with no local tfvars assignment.
Sensitive variables redact CLI output, but the uploaded key is still stored
in OpenTofu state. State and plan files are also ignored by Git.

BIND9 is authoritative for `example.com` only. Use explicit queries as above;
this setup does not change your system resolver.

OpenTofu manages the Docker image, container, volume, and DNS record. Docker
must be running locally. The container's health check and `wait = true` ensure
BIND9 is ready before OpenTofu creates DNS records via `depends_on`.

Zone data and dynamic-update journals persist in the `dns-test_bind-data` Docker volume.
The seed zone is copied only on first startup. If you change `dns_master_zone`,
also update the BIND zone configuration, seed, and healthcheck.

Run `tofu destroy` to remove the DNS record, container, and volume (including
DNS data). The dependency ensures the record is removed before BIND9 stops.
The downloaded image is retained locally.
