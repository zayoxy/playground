# Traefik local playground

Local reverse-proxy experiments with Traefik, whoami, nginx, and two PostgreSQL servers.

## Start and stop

Requires Docker Compose and a modern `psql` client for the database examples.

```bash
docker compose up -d
docker compose ps
```

Stop the stack:

```bash
docker compose down
```

PostgreSQL data persists in local folders beside `compose.yml`:

- `postgres-data/` — first server
- `postgres-data2/` — second server

## Endpoints

| Service           | Address                          | Credentials             |
| ----------------- | -------------------------------- | ----------------------- |
| Traefik dashboard | http://localhost:8080/dashboard/ | —                       |
| whoami            | http://whoami.localhost          | —                       |
| nginx             | http://nginx.localhost           | —                       |
| PostgreSQL 1      | `postgres.localhost:5432`        | `postgres` / `example`  |
| PostgreSQL 2      | `postgres2.localhost:5432`       | `postgres` / `example2` |

This is a local demo configuration with an insecure dashboard and example passwords.

## Why `.localhost` works

`localhost` and names ending in `.localhost` are standardized special-use names. Supporting browsers and system resolvers resolve them to loopback (`127.0.0.1` or `::1`) without needing entries in `/etc/hosts`.

Support varies by client/resolver. From another machine, these names refer to that machine, not this Docker host.

Traefik does not create DNS records or modify `/etc/hosts`. Name resolution gets the connection to your machine; Docker's published ports forward it to Traefik.

> Sources:
>
> - [RFC 6761](https://www.rfc-editor.org/info/rfc6761/#section-6.3)
> - [IANA special-use domain names registry](https://www.iana.org/assignments/special-use-domain-names)

## HTTP routing

Both web services share port 80:

```text
whoami.localhost:80 → Traefik → whoami:80
nginx.localhost:80  → Traefik → nginx:80
```

The browser sends the hostname in the HTTP `Host` header. Traefik matches it against the container's `Host(...)` router rule.

Test without relying on name resolution:

```bash
curl -H 'Host: whoami.localhost' http://127.0.0.1
curl -H 'Host: nginx.localhost' http://127.0.0.1

curl -H http://whoami.localhost
curl -H http://nginx.localhost
```

## PostgreSQL routing on one port

TCP has no HTTP `Host` header. Instead, these connections use **TLS SNI**: the client sends the requested hostname in its TLS handshake.

```text
postgres.localhost:5432  → Traefik → postgres:5432
postgres2.localhost:5432 → Traefik → postgres2:5432
```

Traefik supports PostgreSQL's SSL negotiation, matches `HostSNI(...)`, and terminates TLS using its default self-signed certificate. It forwards unencrypted PostgreSQL traffic over the internal Docker network. Only Traefik publishes port 5432.

Each container needs a unique Traefik router and service name. They share the `postgres` entrypoint, but use `postgres` and `postgres2` as router/service names.

The file provider loads `dynamic.yml`, which defines:

```yaml
tls:
  options:
    postgres:
      alpnProtocols:
        - postgresql
```

Both routers reference `postgres@file` through their `tls.options` labels. This allows PostgreSQL clients offering the `postgresql` ALPN protocol to negotiate TLS successfully.

### Connect with ordinary psql flags

First server; enter password `example`:

```bash
psql -h postgres.localhost -U postgres -d postgres -W
```

Second server; enter password `example2`:

```bash
psql -h postgres2.localhost -U postgres -d postgres -W
```

These commands work with the defaults in this setup:

- Port defaults to `5432`.
- Modern libpq clients enable SNI by default.
- SSL mode defaults to `prefer`: try TLS first, with plaintext fallback allowed. These Traefik routers require TLS.
- The local resolver resolves the `.localhost` hostnames.

### Explicit TLS and loopback settings

To insist on encryption and bypass hostname resolution:

```bash
PGSSLMODE=require PGHOSTADDR=127.0.0.1 \
  psql -h postgres.localhost -p 5432 -U postgres -d postgres -W

PGSSLMODE=require PGHOSTADDR=127.0.0.1 \
  psql -h postgres2.localhost -p 5432 -U postgres -d postgres -W
```

`-h` still supplies the SNI hostname; `PGHOSTADDR` supplies the actual connection IP. Do not replace `-h` with an IP: hostname routing needs the hostname.

`psql` has no dedicated SSL-mode flag. Use `PGSSLMODE` or a connection string:

```bash
psql "host=postgres.localhost hostaddr=127.0.0.1 port=5432 user=postgres dbname=postgres sslmode=require sslsni=1"
```

`sslmode=require` normally accepts the self-signed certificate while requiring encryption. If a root CA file exists (for example `~/.postgresql/root.crt`), libpq's `require` mode also verifies the certificate against it. `verify-ca` and `verify-full` require appropriate trust configuration.

## Multiple databases versus multiple servers

For multiple databases inside one PostgreSQL server, use `-d` to select the database. PostgreSQL handles that selection; Traefik does not inspect the database name.

For separate servers, this setup uses TLS SNI to select the container while sharing one IP and port.

Plain TCP connections do not automatically carry the DNS name used by the client. Without usable SNI, separate servers typically need separate entrypoint ports.

Traefik also supports UDP routing. Protocol-specific routing, such as selecting Minecraft Java servers by the hostname inside a Minecraft handshake, requires a protocol-aware proxy rather than Traefik's generic TCP routing.

## Troubleshooting

Validate configuration and inspect logs:

```bash
docker compose config --quiet
docker compose logs --tail=100 traefik postgres postgres2
```

- **Router defined multiple times:** give every router/service a unique name in its labels. The entrypoint name can be shared.
- **TLS alert: no application protocol:** check `dynamic.yml`, its mount/file-provider configuration, and both routers' `tls.options: postgres@file`.
- **Hostname does not resolve:** use `PGHOSTADDR=127.0.0.1` while keeping the hostname in `-h`.
- **Password authentication failed:** use the password for the selected server. Existing data directories retain their original database credentials.

Apply Compose changes:

```bash
docker compose up -d
```
