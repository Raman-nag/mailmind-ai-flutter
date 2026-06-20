# Production Checklist

Use this checklist before publishing a MailMind AI production APK or backend release.

## Environment Verification

- Confirm the production APK was built with `--dart-define=API_BASE_URL=https://YOUR_PRODUCTION_API_HOST`.
- Confirm no production build points to `http://192.168.1.89:8000`, localhost, private LAN IPs, staging hosts, or tunnel URLs.
- Confirm Android cleartext traffic is disabled or restricted for release builds.
- Confirm backend runs with production mode enabled and debug/reload mode disabled.
- Confirm backend startup fails if required production environment variables are missing.
- Confirm Render deploys from the intended production branch.
- Confirm Render build and start commands match the production backend entrypoint.
- Confirm Render health check path is correct and stable.

## Secret Verification

- Confirm no secrets are committed to the repository.
- Confirm `.env` files are not committed.
- Confirm JWT signing secrets are high entropy and stored only in Render secrets/environment variables.
- Confirm OAuth client secrets are stored only in Render secrets/environment variables.
- Confirm database credentials are stored only in Render secrets/environment variables.
- Confirm Chroma credentials or service tokens are stored only in Render secrets/environment variables.
- Confirm OpenAI, Google, Gmail, or other provider API keys are stored only in Render secrets/environment variables.
- Confirm Android `key.properties` and `upload-keystore.jks` exist only on the release machine.
- Confirm logs redact `Authorization`, cookies, passwords, OAuth tokens, refresh tokens, Gmail payloads, and memory contents.

## OAuth Verification

- Confirm Google OAuth consent screen is configured for production.
- Confirm production redirect URI exactly matches the backend callback route.
- Confirm OAuth `state` is generated, stored, and validated server-side.
- Confirm requested Gmail scopes are the minimum required for the app.
- Confirm Gmail OAuth tokens are encrypted at rest.
- Confirm token refresh failures produce a safe reconnect flow.
- Confirm revoked Google access is handled cleanly.
- Confirm OAuth errors do not expose client secrets, refresh tokens, stack traces, or raw provider responses.

## Database Verification

- Confirm production database URL points to the production database only.
- Confirm database TLS/SSL is enabled when supported by the provider.
- Confirm production database credentials are not shared with development or staging.
- Confirm migrations have been applied successfully.
- Confirm backups are enabled and restore procedure is documented.
- Confirm database logs do not include passwords, JWTs, OAuth tokens, Gmail content, or full user memory records.
- Confirm least-privilege database users are used where supported.

## Chroma Verification

- Confirm Chroma endpoint or persistence path points to the production instance only.
- Confirm Chroma credentials are stored outside source control.
- Confirm Chroma network access is private or authenticated.
- Confirm user memory embeddings are isolated by user ID or tenant boundary.
- Confirm deleted memories are removed from Chroma or excluded from retrieval.
- Confirm Chroma logs do not expose raw memory content or sensitive user data.
- Confirm backups or rebuild procedures exist for production vector data.

## APK Verification

- Confirm `pubspec.yaml` version name and version code are correct.
- Confirm APK is release-signed with the upload keystore.
- Confirm APK was built with the production HTTPS API base URL.
- Confirm APK does not log bearer tokens, Gmail payloads, email bodies, memory contents, or raw backend errors.
- Confirm login works against production backend.
- Confirm Gmail connect and sync work against the production OAuth client.
- Confirm chat works against production backend.
- Confirm memory create, retrieve, and delete flows work against production backend and Chroma.
- Confirm installing, launching, force closing, and reopening the APK works on a physical Android device.
- Confirm release artifact is stored in the approved distribution location.
