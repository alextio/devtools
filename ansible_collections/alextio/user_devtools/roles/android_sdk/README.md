# alextio.user_devtools.android_sdk

Install the Android SDK: `sdkmanager`, `avdmanager` and the SDK packages you
list.

Downloads the pinned command-line tools for the host's platform, checks their
sha256, unpacks them under `~/.local/opt/android_sdk/<version>` and puts
`sdkmanager` and `avdmanager` in `~/.local/bin`. Uses
`alextio.user_devtools.release_install`.

Then installs `android_sdk_packages` into `android_sdk_home` with
`sdkmanager`. It adds missing packages, and never updates or removes one.

Writes `~/.config/shell.d/android_sdk.sh`, which sets `ANDROID_HOME` and puts
`adb` and `emulator` on PATH. Scripts and services that don't read it need
`ANDROID_HOME` in their own environment.

## What is pinned

- The command-line tools, by version and sha256. They stay on 22.0: from 23.0,
  `sdkmanager` downloads an unpinned program when it first runs.
- Packages with a version in their name, such as `ndk;29.0.14206865`, by that
  version. `platform-tools` and `emulator` have none, so you get the current
  release. `sdkmanager` checks packages against Google's own checksums.

## Requirements

- Linux on x86_64, or macOS on x86_64 or arm64. Google has no SDK tools for
  Linux on arm64.
- No `become`: run the play as the user who gets the tool.

## Role variables

| Variable | Default | Description |
|----------|---------|-------------|
| `android_sdk_version` | `"15859902"` | Build number of the command-line tools to install (release 22.0). |
| `android_sdk_sha256` | checksums of the pinned version | sha256 of the command-line tools per `<system>_<architecture>`. |
| `android_sdk_home` | `~/Library/Android/sdk` on macOS, `~/Android/Sdk` on Linux | ANDROID_HOME, where the SDK packages go. |
| `android_sdk_packages` | `[]` | SDK packages to install, as `sdkmanager --list` names them. |
| `android_sdk_accept_licenses` | `false` | Whether you accept [the packages' licences](https://developer.android.com/studio/terms). Needed to install any. |
| `android_sdk_privacy_env` | `{}` | Environment `sdkmanager` and `avdmanager` always run with. They have no telemetry switch, so it's empty. |

The full argument spec is in `meta/argument_specs.yml`.

## Dependencies

`alextio.user_devtools.temurin`, for Java.

## Example playbook

What a [NitroUI](https://nitro-ui.com) 0.8 app needs to build for Android,
with an emulator for an arm64 Mac. It takes several GB.

```yaml
- name: Install what a NitroUI Android build needs
  hosts: workstations
  roles:
    - role: alextio.user_devtools.bun
    - role: alextio.user_devtools.android_sdk
      vars:
        android_sdk_accept_licenses: true
        android_sdk_packages:
          - platform-tools
          - platforms;android-36
          - build-tools;36.0.0
          - ndk;29.0.14206865
          - cmake;3.22.1
          # To run the app in an emulator:
          - emulator
          - system-images;android-36;google_apis;arm64-v8a
```

## License

MIT
