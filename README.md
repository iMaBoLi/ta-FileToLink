# Telegram Local Bot API for FileToLink

Standalone Railway service for the official [Telegram Bot API server](https://github.com/tdlib/telegram-bot-api). It enables FileToLink to use Telegram's **Local Bot API mode**, removing the hosted Bot API's 20 MB download limit.

## What this service does

- Uses the prebuilt `aiogram/telegram-bot-api` container image, which packages the upstream Telegram Bot API server. This avoids compiling the large C++ codebase during every Railway build.
- Runs in local mode and listens on port `8081`.
- Persists Telegram Bot API state in `/var/lib/telegram-bot-api`.
- Is intended to be reached by the FileToLink bot over Railway private networking; a public domain is not required.

Telegram Local Bot API supports downloads without a size limit and uploads up to 2000 MB. FileToLink's own per-file limit, account quota, and available storage still apply.

## Deploy on Railway

1. Create a new Railway service from this repository: `iMaBoLi/ta-FileToLink`.
2. Set the service name to `telegram-api` (recommended, because the private hostname below uses this name).
3. In **Variables**, add:
   - `TELEGRAM_API_ID` — API ID from [my.telegram.org](https://my.telegram.org).
   - `TELEGRAM_API_HASH` — API hash from [my.telegram.org](https://my.telegram.org).
4. Attach a Railway Volume and set its mount path to exactly `/var/lib/telegram-bot-api`.
5. Do not generate a public domain. The bot should connect through Railway private networking.
6. Deploy and check the service logs for a successful startup and a listener on port `8081`.

The repository includes a root `Dockerfile` and `railway.toml`; no custom Dockerfile path or start command is needed. The image is pulled from the container registry instead of being compiled on Railway.

## Connect FileToLink

In the **FileToLink bot service** (not this API service), add this Railway Variable:

```env
TELEGRAM_API_BASE=http://telegram-api.railway.internal:8081
```

If you used a different Railway service name, replace `telegram-api` with that service's private domain. Both services must be in the same Railway project and environment.

Then redeploy FileToLink. Its existing integration uses Aiogram's local Bot API mode when `TELEGRAM_API_BASE` is set.

## Important first-time migration

Telegram requires a bot to call `logOut` on the hosted Bot API before it can be used with a Local Bot API server. FileToLink performs this once when it first detects `TELEGRAM_API_BASE`, then records the migration marker in its own persistent storage volume.

- Keep the FileToLink storage volume mounted at `/app/storage`.
- Do not run another copy of this bot against the hosted Bot API after migration.
- Do not repeatedly delete FileToLink's migration marker; doing so can trigger another `logOut` attempt.
- Keep this API service's volume attached so its local Bot API state survives restarts and deployments.

## Security

- Keep this service private; do not expose port 8081 to the public internet.
- Never commit `TELEGRAM_API_ID`, `TELEGRAM_API_HASH`, or the bot token.
- Only the FileToLink service needs the `TELEGRAM_API_BASE` variable. The bot token is not required by this service's environment.

## Local run

```bash
docker run --rm -p 8081:8081 \
  -e TELEGRAM_API_ID=YOUR_API_ID \
  -e TELEGRAM_API_HASH=YOUR_API_HASH \
  -v telegram-api-data:/var/lib/telegram-bot-api \
  aiogram/telegram-bot-api:10.5
```

Source: [Telegram Bot API server](https://github.com/tdlib/telegram-bot-api). The Docker image is an unofficial container packaging maintained by the Aiogram project.
