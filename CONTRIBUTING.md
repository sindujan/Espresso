# Contributing to Espresso

Thanks for helping. Espresso is a free, open-source keep-awake app for the Mac, maintained by Sindujan De Silva (Studio SinX).

## Ground rules

- **Keystrokes stay minimal.** Espresso can send keystrokes, so any change near `Keypress` needs a test and must keep these rules:
  - the only key ever sent is F15;
  - it's sent only while Espresso is on **and** the user has turned on Stay Available;
  - Espresso never reads, logs or records keyboard input.
- **Nothing is left behind.** Turning Espresso off or quitting must release every power assertion. `PowerAssertionTests` checks this against macOS itself.
- **Privacy.** No network code, analytics, telemetry or tracking. See [PRIVACY.md](PRIVACY.md).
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
4. The **Release** workflow builds the DMG, checks that the tag matches `VERSION`, and publishes a GitHub Release with the DMG and its SHA-256 checksum.
