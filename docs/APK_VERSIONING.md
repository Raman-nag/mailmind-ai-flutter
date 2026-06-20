# APK Versioning

MailMind AI uses Flutter's `pubspec.yaml` version field as the source for Android release versions.

Flutter format:

```yaml
version: 1.0.0+1
```

Android mapping:

- `versionName`: the user-visible version before `+`, such as `1.0.0`.
- `versionCode`: the monotonically increasing integer after `+`, such as `1`.

## Version Name Strategy

Use semantic release names:

```text
MAJOR.MINOR.PATCH
```

- Increase `MAJOR` for incompatible or large product changes.
- Increase `MINOR` for new user-facing features.
- Increase `PATCH` for bug fixes, polish, and release corrections.

Examples:

- `1.0.0`: first production release.
- `1.1.0`: new chat or Gmail workflow capability.
- `1.1.1`: bug fix after `1.1.0`.
- `2.0.0`: major product or data model change.

## Version Code Strategy

Increase `versionCode` for every APK uploaded or shared for release testing. Never reuse a previous release `versionCode`.

Recommended strategy:

```text
versionCode = release build number
```

Start at `1` and increment by `1` for every release candidate and production build.

## Release Numbering Examples

```yaml
version: 1.0.0+1
```

First production candidate.

```yaml
version: 1.0.0+2
```

Second build for the same user-visible release after fixing a release-blocking issue.

```yaml
version: 1.0.1+3
```

Patch release with a new user-visible version.

```yaml
version: 1.1.0+4
```

Feature release after `1.0.x`.

Before running a release build, update `pubspec.yaml`, then verify Gradle receives the values through:

```kotlin
versionCode = flutter.versionCode
versionName = flutter.versionName
```
