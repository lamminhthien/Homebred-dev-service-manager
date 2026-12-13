# Homebrew Dev Service Manager

A macOS app for finding Homebrew formulae and managing services for the current
user. It does not manage system-wide, root-owned services.

## Build and run

Requires macOS 13 or later and Xcode with its command-line tools selected.
There are no third-party package dependencies.

```sh
swift run HomebrewServiceManager
```

To build a universal app and DMG for Apple Silicon and Intel Macs:

```sh
sh scripts/build-app.sh
```

The script prints the paths to the app and DMG in a new directory under
`dist/`. Open the DMG and drag the app to Applications. The build requires
macOS 13 or later. Compatibility on every Mac cannot be guaranteed.

By default the app is not signed with a Developer ID or notarized. Gatekeeper
may block it on another Mac. For distribution, use an Apple Developer ID
Application certificate and a preconfigured `notarytool` Keychain profile:

```sh
xcrun notarytool store-credentials PROFILE
sh scripts/build-app.sh \
  --sign "Developer ID Application: NAME (TEAMID)" \
  --notarize-profile PROFILE
```

The script submits the DMG to Apple and staples its ticket only when the
profile is explicitly supplied. Code signing and notarization require valid
Apple credentials and network access. The script retains its build
intermediates in the generated directory.

If Swift reports that the SwiftUI macro plugin is missing while the standalone
Command Line Tools are selected, use Xcode's toolchain instead:

```sh
export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
swift test
sh scripts/build-app.sh
```

## Use and limitations

- Homebrew installation opens the official interactive installer in Terminal.
  macOS may ask for permission to control Terminal. Complete the installer
  prompts there, then refresh in the app.
- **Run** starts without registering at login; **Start** and **Restart**
  register at login; **Stop** stops and unregisters. **Uninstall** removes the
  selected Homebrew formula after confirmation; its data and configuration may
  remain on disk. A running process is not necessarily ready to accept
  connections.
- The catalog includes PostgreSQL, MySQL, MariaDB, Kafka, Redis and MinIO, and
  formula search can find other Homebrew packages. Not all packages provide a
  service. MySQL and MariaDB may conflict. Homebrew has deprecated its MinIO
  formula and may disable it.
- Cerbos is a third-party cask, not a Homebrew service. Installing it requires
  trusting its official tap. The app can create its own user LaunchAgent for
  Cerbos at login; it requires a policy directory and explicit confirmation.
  Cerbos may listen on all network interfaces. Other Cerbos processes are not
  managed.
- Configuration paths and default ports are hints, not proof of active
  configuration. Observed listening ports are best effort. Credentials are not
  discovered or displayed.

Run the tests with `swift test`. They use temporary files and mocked launchd
operations; they do not install packages or change real services.
