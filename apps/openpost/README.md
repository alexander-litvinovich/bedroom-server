# OpenPost

OpenPost uses its bundled PostgreSQL and stores uploaded media in `data/`.
Deploy from a stable directory on the storage disk so the live stack can outlast
the Git worktree.

```bash
install -d -m 700 /media/storage/selfhost/openpost
install -m 644 apps/openpost/docker-compose.yml /media/storage/selfhost/openpost/
cd /media/storage/selfhost/openpost
```

On a new deployment, create `.env` once:

```bash
(
  set -C
  umask 077
  printf 'OPENPOST_BIND_IP=192.168.100.22\nOPENPOST_APP_URL=http://192.168.100.22:8095\nOPENPOST_JWT_SECRET=%s\nOPENPOST_ENCRYPTION_KEY=%s\n' \
    "$(openssl rand -base64 32)" "$(openssl rand -base64 32)" > .env
)
docker compose up -d --wait
curl -fsS http://192.168.100.22:8095/api/v1/ready
```

Register the first account on the LAN before exposing the service. OpenPost
makes that account the instance administrator.

Stop OpenPost before copying `data/` so the bundled PostgreSQL backup is
consistent. Keep `data/`, `.env` and `docker-compose.yml` together in a private
backup. Preserve the secrets in `.env` on restores and upgrades.
[OpenPost backup guide](https://openpo.st/docs/self-hosting/maintenance#back-up-the-data-folder)

## Home network HTTPS

NGINX Proxy Manager serves `https://openpost.home.litvinovich.dev` and forwards to
`http://192.168.100.22:8095`. With this Docker port mapping, OpenPost sees proxy
connections from its Docker bridge gateway. Find that address with:

```bash
docker network inspect openpost_default --format '{{(index .IPAM.Config 0).Gateway}}'
```

Set `OPENPOST_APP_URL=https://openpost.home.litvinovich.dev` and set
`OPENPOST_TRUSTED_PROXY_CIDRS` to that gateway with a `/32` suffix. Apply the
changes with `docker compose up -d --wait`. If the bridge is recreated, check
its gateway again. OpenPost uses the proxy's forwarded scheme to validate
browser requests such as workspace creation.

## Social accounts

Register each callback using the HTTPS origin configured in `OPENPOST_APP_URL`.
For networks that fetch uploaded media, make the URLs under `/media/` reachable
from outside the LAN before publishing. Keep the backend port private.
[OpenPost reverse proxy guide](https://openpo.st/docs/self-hosting/reverse-proxy)

The callback format is `https://<domain>/api/v1/accounts/<provider>/callback`.
Most provider apps can be configured under Settings → Advanced → Configuration
→ Provider apps. After applying the settings, connect your accounts from Accounts.

| Provider | Setup |
| --- | --- |
| `threads` | Create a Threads API app in Meta. For development testing, use accounts with app roles. [Threads guide](https://openpo.st/docs/self-hosting/integrations/threads) |
| `instagram` | Use a Business or Creator account. This deployment uses Meta Unified Login. See the configuration below. [Instagram guide](https://openpo.st/docs/self-hosting/integrations/instagram) |
| `youtube` | Enable YouTube Data API v3 and create a Web OAuth client in Google Cloud. YouTube classifies square or vertical videos up to three minutes as Shorts. [YouTube setup](https://openpo.st/docs/self-hosting/integrations/youtube), [Shorts rules](https://support.google.com/youtube/answer/15424877) |
| `tiktok` | Enable Login Kit and Content Posting API, then verify the public media domain or URL prefix. For inbox-only use, set `OPENPOST_DISABLE_TIKTOK_DIRECT_POST=true` and request `video.upload`. Finish the post in TikTok. TikTok excludes tools for accounts you or your team manage from public Direct Post approval. [TikTok setup](https://openpo.st/docs/self-hosting/integrations/tiktok), [TikTok Direct Post rules](https://developers.tiktok.com/docs/en/content-sharing-guidelines) |

### Instagram Unified Login

Register `https://openpost.home.litvinovich.dev/api/v1/accounts/instagram/callback`
in the Meta app. The OpenPost settings form has no `config_id` field. Set the
Instagram entry in `/media/storage/selfhost/openpost/.env`, which Compose
already loads. Replace the placeholders with the Meta App ID, App Secret and
Facebook Login for Business Configuration ID. Keep any existing provider entries
in the same JSON array and keep the `.env` file private with mode `0600`.

```dotenv
OPENPOST_PROVIDER_APPS='[{"provider":"instagram","client_id":"META_APP_ID","client_secret":"META_APP_SECRET","redirect_uri":"https://openpost.home.litvinovich.dev/api/v1/accounts/instagram/callback","config_id":"META_LOGIN_CONFIG_ID"}]'
```

Run `docker compose up -d --wait openpost` from the deployment directory to apply
an `.env` change. In OpenPost, go to Accounts → Instagram → Continue with Facebook
and share the intended Instagram profile from its Meta business portfolio.

## Public media for publishing

See [Media gateway](media-gateway/README.md) for the separate Nginx Compose
project and the public media-only Cloudflare route. Keep OpenPost itself private.
