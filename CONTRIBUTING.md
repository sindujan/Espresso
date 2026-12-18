# Contributing to Espresso

Thanks for helping. Espresso is a free, open-source keep-awake app for the Mac, maintained by Sindujan De Silva (Studio SinX).

## Ground rules

- **Nothing is left behind.** Turning Espresso off or quitting must release every power assertion. `PowerAssertionTests` checks this against macOS itself.
- **Privacy.** No analytics, telemetry or tracking. The only network use is Sparkle's update check; don't add any other, and don't turn on Sparkle's system profiling. See [PRIVACY.md](PRIVACY.md).
- Be kind. This project follows the [Code of Conduct](CODE_OF_CONDUCT.md).

## Reporting a bug or asking for a feature

Open an issue and pick the matching form. For security problems, don't open a public issue: see [SECURITY.md](SECURITY.md).

## Building and testing

You need macOS 14 or later and either Xcode or just the Xcode Command Line Tools (`xcode-select --install`).

```bash
./scripts/test.sh          # run the tests
./scripts/build-app.sh     # build build/Espresso.app
./scripts/build-dmg.sh     # build build/Espresso-<version>.dmg
./scripts/install.sh       # build and install into /Applications
```

To check the power assertions while Espresso is on:

```bash
pmset -g assertions | grep Espresso
```

## Pull requests

1. Fork the repository and create a branch from `main`.
2. Keep each pull request to one change. Add or update tests in `Tests/EspressoCoreTests`.
3. Run `./scripts/test.sh` before you push. CI runs it on every pull request.
4. Add a line under **Unreleased** in [CHANGELOG.md](CHANGELOG.md).
5. Describe what changed and how you checked it, including screenshots for UI changes.

By contributing, you agree that your contribution is licensed under the project's [MIT License](LICENSE).

## Releases (maintainer)

Espresso uses [Semantic Versioning](https://semver.org): `MAJOR.MINOR.PATCH`.

1. Set the new version in the `VERSION` file (for example `1.1.0`).
2. In `CHANGELOG.md`, rename **Unreleased** to `[1.1.0] - YYYY-MM-DD` and update the compare links.
3. Commit both, then tag and push:
   ```bash
   git tag -a v1.1.0 -m "Espresso 1.1.0"
   git push origin main v1.1.0
   ```
4. The **Release** workflow builds the DMG, checks that the tag matches `VERSION`, and publishes a GitHub Release with the DMG, its SHA-256 checksum, `Espresso-<version>.zip` and `appcast.xml`. The last two are what the built-in updater downloads. Installed copies of Espresso find the new version within a day.

### The update signing key

Updates are signed with an EdDSA key. Its public half is `SUPublicEDKey` in `Resources/Info.plist`; Espresso installs only updates signed with the matching private key.

- The private key lives in the maintainer's login keychain (account `com.studiosinx.Espresso`), created by Sparkle's `generate_keys`. Back it up, for example by exporting it to a password manager. **If it's lost, installed copies can never be updated again.**
- The Release workflow reads it from the repository secret `SPARKLE_PRIVATE_KEY`. To set or replace it (Sparkle's tools appear after the first `./scripts/build-app.sh`):
  ```bash
  .build/artifacts/sparkle/Sparkle/bin/generate_keys --account com.studiosinx.Espresso -x /dev/stdout | gh secret set SPARKLE_PRIVATE_KEY -R sindujan/Espresso
  ```
- Never commit the private key or paste it into an issue or pull request.
