# Penpot

## Setup

1. Copy the Penpot settings from the root `.env.example` into the root `.env`.
   The `apps/penpot/.env` symlink points to that file.
2. Set `PENPOT_SECRET_KEY` with `openssl rand -hex 64` and
   `PENPOT_DATABASE_PASSWORD` with `openssl rand -hex 32`. Save both values for
   future restarts and restores.
3. Keep the loopback defaults for access from the Docker host. On the bedroom
   server, set `PENPOT_BIND_IP=192.168.100.22` and
   `PENPOT_PUBLIC_URI=https://penpot.home.litvinovich.dev`. NGINX Proxy Manager
   terminates HTTPS and forwards HTTP and WebSocket traffic to
   `192.168.100.22:9001`.

Run these commands in `apps/penpot`:

```bash
./up.sh
docker compose ps
```

Open `PENPOT_PUBLIC_URI` in your browser and choose **Create an account**.
Anyone who can reach Penpot can register. Use this setup on a trusted network.
Use the HTTPS hostname on the bedroom server so API requests use the same
origin and browsers accept Penpot's secure session cookies.

## Sessions

A stolen session cookie can grant access for up to 180 days. Use trusted devices only.

The backend sets both [session limits](https://help.penpot.app/technical-guide/configuration/#session-expiration)
to 4320 hours (180 days). Activity cannot extend a session past 180 days
from sign-in. After the backend is recreated, sign in again to start a full
180-day session. Clearing cookies ends access on that device sooner.

## MCP server

Penpot's MCP endpoint is `https://penpot.home.litvinovich.dev/mcp/stream`.
The frontend forwards MCP traffic to the `penpot-mcp` container on the Compose
network. NGINX Proxy Manager forwards the WebSocket connection for
`/mcp/ws`.

On Penpot 2.19.5, open **Your account → Integrations → MCP Server**, enable it,
and generate an MCP key. Copy the server URL from Penpot into your MCP client
as a Streamable HTTP server. The URL contains your key, so keep it private.
Open a design file and choose **MCP → Connect** to give the client access to
that file. See the [Penpot MCP guide](https://help.penpot.app/mcp/).

Before connecting a client, add this location to the Penpot proxy host's
**Advanced** configuration in NGINX Proxy Manager so it does not record MCP
keys in its access or error logs:

```nginx
location = /mcp/stream {
    access_log off;
    error_log /dev/null;
    proxy_http_version 1.1;
    proxy_buffering off;
    include conf.d/include/proxy.conf;
}
```

Keep existing proxy logs and Penpot's Docker logs restricted to
administrators. Regenerate any MCP key that was used before logging was
disabled on this route.

## Stop, update, and back up

Run `./down.sh` to stop Penpot. Compose keeps the PostgreSQL and uploaded asset
volumes.

Before upgrading, back up PostgreSQL and the `penpot_assets` volume and check
the [release notes](https://github.com/penpot/penpot/releases). Set the desired
`PENPOT_VERSION` in the root `.env` and run `./update.sh` to pull the images and
restart. Review changes to the upstream Compose file during upgrades.

See the [Penpot Docker guide](https://help.penpot.app/technical-guide/getting-started/docker/)
for HTTPS and backups.
