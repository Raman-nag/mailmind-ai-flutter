# Security Review

Scope: Sprint 9 Stage 6 review of the MailMind AI workspace available at `C:\Users\raman\OneDrive\Desktop\mailmind_ai`.

This workspace contains the Flutter client and Android configuration. No backend source files, `.env` files, Docker files, database config, Chroma config, or Render deployment files were present in this checkout, so backend and Render findings are based on missing local evidence plus the client contract.

## Files Reviewed

- `lib/constants/api_constants.dart`
- `lib/network/api_constants.dart`
- `lib/network/dio_client.dart`
- `lib/network/auth_interceptor.dart`
- `lib/core/token_storage.dart`
- `lib/core/services/auth_storage_service.dart`
- `lib/features/auth/data/services/auth_service.dart`
- `lib/features/auth/data/models/login_response.dart`
- `lib/features/profile/data/services/gmail_service.dart`
- `lib/features/inbox/data/services/email_service.dart`
- `lib/features/chat/data/services/chat_service.dart`
- `lib/features/memory/data/services/memory_service.dart`
- `lib/features/memory/presentation/screens/memory_screen.dart`
- `lib/features/dashboard/data/services/dashboard_service.dart`
- `android/app/src/main/AndroidManifest.xml`
- `android/app/build.gradle.kts`
- `android/.gitignore`
- `.gitignore`
- `pubspec.yaml`
- `docs/APK_RELEASE_CHECKLIST.md`
- `docs/APK_VERSIONING.md`
- `android/signing_guide.md`

## Findings

| ID | Severity | Area | Finding | Recommended Fix |
| --- | --- | --- | --- | --- |
| SEC-001 | High | Backend and deployment review coverage | Backend source and Render deployment configuration are not present in this workspace. Authentication, JWT signing, CORS, production settings, health endpoint behavior, database settings, Chroma settings, and Render environment variables cannot be fully verified from local code. | Review the backend repository before production release. Require a separate backend security signoff covering auth, JWT, CORS, OAuth, database, Chroma, logging, health endpoints, and Render settings. |
| SEC-002 | High | Transport security | The client still has a development fallback API base URL of `http://192.168.1.89:8000`, and Android main manifest allows cleartext traffic with `android:usesCleartextTraffic="true"`. | For production APKs, pass an HTTPS API URL using `--dart-define=API_BASE_URL=https://...`. Remove or restrict cleartext traffic before production, ideally by using release-specific network security configuration. |
| SEC-003 | High | Logging and information leakage | Previous client code logged bearer tokens, email response bodies, login error payloads, and Dio request headers/bodies. This risks exposure of JWTs, email contents, memory data, and credentials in device logs. | Safe hardening applied: Dio logger is debug-only and no longer logs request headers; direct token and email body prints were removed; memory logs are debug-only. Continue backend log review to ensure no secrets, OAuth tokens, Gmail payloads, JWTs, or PII are logged server-side. |
| SEC-004 | High | JWT handling | Client stores a bearer access token in `flutter_secure_storage`, but backend JWT algorithm, expiry, issuer/audience validation, refresh strategy, revocation, and rotation are not visible. | Backend should use strong asymmetric or high-entropy symmetric signing keys from Render secrets, short access-token TTLs, refresh-token rotation if refresh tokens exist, strict issuer/audience checks, and server-side revocation for compromised sessions. |
| SEC-005 | High | OAuth configuration | Gmail OAuth client configuration and callback validation are not visible. The client trusts `/api/v1/gmail/connect` to return an `authorization_url` and opens it externally. | Backend must generate OAuth URLs with exact registered redirect URIs, use and validate `state`, request least-privilege Gmail scopes, store OAuth tokens encrypted, rotate/revoke tokens safely, and reject unregistered redirect targets. |
| SEC-006 | High | CORS | No backend CORS configuration is present for review. Overly broad CORS would be risky for web clients and admin/test tooling. | In production, allow only explicit origins required by the deployed app and admin tools. Do not use `*` with credentials. Restrict methods and headers to the API contract. |
| SEC-007 | Medium | Secret management | No committed backend secrets were found in this Flutter workspace. Android signing docs correctly avoid keystore creation, and `android/.gitignore` excludes `key.properties`, `*.jks`, and `*.keystore`. Backend secret storage could not be verified. | Keep all secrets in Render environment variables or a managed secret store. Never commit OAuth client secrets, JWT secrets, database URLs, Chroma credentials, OpenAI/API keys, Gmail tokens, or APK signing material. |
| SEC-008 | Medium | Environment variable usage | The client previously required source edits for API URL changes. It now supports compile-time `API_BASE_URL`, but backend env validation is not visible. | Backend startup should fail fast when required production env vars are missing or still set to development defaults. Client release builds must provide `API_BASE_URL` explicitly. |
| SEC-009 | Medium | Production error disclosure | Some client flows display backend error detail directly to users. If backend returns stack traces or internal messages, they may leak implementation details. | Backend should return sanitized error messages and correlation IDs. Client should prefer user-safe generic messages for authentication, Gmail sync, memory, and inbox failures. |
| SEC-010 | Medium | Health endpoints | No backend health endpoint implementation is present. Health endpoints can leak version, database URLs, dependency errors, or provider metadata if too verbose. | Expose a minimal unauthenticated `/health` or `/ready` response. Keep detailed dependency diagnostics authenticated or internal-only. |
| SEC-011 | Medium | Render deployment | No `render.yaml` or Render service configuration was found. Production instance type, branch, build command, start command, env vars, health check path, TLS assumptions, and auto-deploy policy cannot be verified. | Document Render settings outside the repo or add a secret-free `render.yaml`. Verify production env vars, health check path, build/start commands, autoscaling, log retention, and deploy branch. |
| SEC-012 | Low | Duplicate API constants | Two API constants files exist: `lib/constants/api_constants.dart` and `lib/network/api_constants.dart`. Both are now aligned, but duplication can cause future drift. | Later, consolidate to one API constants source after the release if architecture cleanup is allowed. |

## Safe Hardening Changes Applied

- `lib/network/dio_client.dart`: `PrettyDioLogger` now runs only in `kDebugMode`, and request headers are not logged.
- `lib/constants/api_constants.dart`: API base URL can now be supplied with `--dart-define=API_BASE_URL=...`.
- `lib/network/api_constants.dart`: same `API_BASE_URL` support added for the legacy/duplicate import path.
- `lib/features/inbox/data/services/email_service.dart`: removed bearer token logging and email response body logging; failure messages no longer include full response bodies.
- `lib/features/auth/data/services/auth_service.dart`: login diagnostics are debug-only.
- `lib/features/memory/presentation/screens/memory_screen.dart`: memory diagnostics are debug-only and raw memory objects are no longer printed.

## Deployment Recommendations

1. Build production APKs with an HTTPS backend URL:

```powershell
flutter build apk --release --dart-define=API_BASE_URL=https://YOUR_PRODUCTION_API_HOST
```

2. Do not release with `http://192.168.1.89:8000` or any private LAN address.
3. Remove or restrict `android:usesCleartextTraffic="true"` before public release.
4. Confirm backend uses HTTPS only and redirects or rejects HTTP traffic.
5. Store JWT signing keys, OAuth client secrets, database URLs, Chroma credentials, and API keys only in Render environment variables or a managed secret store.
6. Verify Render production settings from the Render dashboard or a secret-free `render.yaml` before release.
7. Verify backend logging redacts `Authorization`, cookies, OAuth tokens, Gmail content, memory content, passwords, and API keys.
8. Confirm health endpoints return only minimal status and do not expose dependency internals publicly.
9. Add backend security tests for auth-required routes, expired JWTs, invalid JWT signatures, CORS origin rejection, OAuth state validation, and missing env vars.
10. Perform a final APK smoke test using the release backend and the production OAuth client.

## Unresolved Risks

- Backend auth implementation was not available for code review.
- JWT signing configuration and token TTLs were not available for code review.
- Gmail OAuth backend configuration was not available for code review.
- CORS middleware settings were not available for code review.
- Database and Chroma connection/security configuration were not available for code review.
- Render service configuration was not available for code review.
- `android:usesCleartextTraffic="true"` remains in the main manifest and must be addressed before production release.
- The development fallback API URL remains for local builds; production builds must override it with `--dart-define`.
