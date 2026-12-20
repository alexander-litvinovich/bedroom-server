# OpenPost public media gateway

The gateway is a separate Compose project. It exposes signed downloads only; the app, admin UI, API and cookies are not exposed. OpenPost verifies each expiring signature, so no per-file list or per-file tunnel rule is needed. A valid signed URL is a bearer link: a holder can read the specified file until it expires, even if the attachment is still in a draft.

## Restore on Bedroom Server

1. Start the regular OpenPost stack first. Its default Docker network is `openpost_default`, with service DNS name `openpost`. Keep the app URL private. Set `OPENPOST_MEDIA_URL=https://openpost-media.litvinovich.dev/media` in the OpenPost stack's private .env. If restoring the app, use its private backup separately.
2. Copy this directory's `docker-compose.yml` and `nginx.conf` into `/media/storage/selfhost/openpost-media-gateway`. In that directory's own local .env, set `OPENPOST_MEDIA_BIND_IP` to the LAN address the Cloudflare connector can reach (use the default loopback only when the connector can reach host loopback). Set `OPENPOST_DOCKER_NETWORK` only if the OpenPost network name differs. The port is 8096. Do not bind it to all interfaces.
3. Run `docker compose config --quiet`, then `docker compose up -d`. If restoring over the current standalone container, the Compose service cannot adopt it by name: plan a cutover and stop/remove only the old gateway container before creating the Compose-managed one. Leave OpenPost running. Do not run two gateway containers on that port.
4. In Cloudflare, reuse the existing tunnel and add one public application route: hostname `openpost-media.litvinovich.dev`, path regex `^/media/`, origin `http://<gateway-LAN-IP>:8096`. Configure a cache rule matching only that hostname: **Bypass cache** at the edge, **Respect origin** for Browser TTL. Leave the admin host and API outside the tunnel. Keep the Cloudflare connector token in its existing secret storage.
5. From outside the LAN, check that a fresh signed media URL gives 200 (or 206 with a range) with no caching, a missing or incorrect signature is denied, and POST, /api and the root are denied. Do not share signed URLs in logs or repo files.

The repository does not contain production .env files, database dumps, account tokens, media or Cloudflare credentials.
