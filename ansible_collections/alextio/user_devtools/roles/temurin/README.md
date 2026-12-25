# alextio.user_devtools.temurin

Install the Eclipse Temurin JDK (Java) and set `JAVA_HOME`.

Downloads the pinned release file for the host's platform, checks its
sha256, unpacks it under `~/.local/opt/temurin/<version>` and puts `java`,
`javac`, `jar` and `keytool` in `~/.local/bin`. Uses
`alextio.user_devtools.release_install`.

Writes `~/.config/shell.d/temurin.sh`, which sets `JAVA_HOME`. Scripts and
services that don't read it need `JAVA_HOME` in their own environment. On
macOS, `/usr/libexec/java_home` doesn't find this JDK.

The default is Java 17, which Android builds use. To upgrade, change
`temurin_version` and `temurin_sha256`.

## Requirements

- Linux (glibc) or macOS, on x86_64 or aarch64 (arm64).
- No `become`: run the play as the user who gets the tool.

## Role variables

| Variable | Default | Description |
|----------|---------|-------------|
| `temurin_version` | `"17.0.21.1+2"` | Temurin release to install, as `<version>+<build>`. |
| `temurin_sha256` | checksums of the pinned version | sha256 of the release file per `<system>_<architecture>`. |
| `temurin_privacy_env` | `{}` | Environment the JDK's commands always run with. The JDK sends no telemetry, so it's empty. |

The full argument spec is in `meta/argument_specs.yml`.

## Dependencies

None.

## Example playbook

```yaml
- name: Install Java
  hosts: workstations
  roles:
    - role: alextio.user_devtools.temurin
```

## License

MIT
