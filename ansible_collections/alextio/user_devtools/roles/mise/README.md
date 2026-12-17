# alextio.user_devtools.mise

Install mise from its release files.

Downloads the pinned release file for the host's platform (the static
musl build on Linux), checks its sha256, saves it under
`~/.local/opt/mise/<version>` and puts `mise` in `~/.local/bin` with
bash completion, which also completes the arguments of a project's
tasks. Uses `alextio.user_devtools.release_install`.

The role only installs the command. It doesn't run `mise activate`, so
mise doesn't manage tool versions in your shell unless you set that up.

## Requirements

- Linux or macOS, on x86_64 or aarch64 (arm64).
- No `become`: run the play as the user who gets the tool.

## Role variables

| Variable | Default | Description |
|----------|---------|-------------|
| `mise_version` | `"2026.12.10"` | Release to install. |
| `mise_sha256` | checksums of the pinned version | sha256 of the release file per `<system>_<architecture>`. |
| `mise_privacy_env` | `{MISE_USE_VERSIONS_HOST: "false"}` | Environment the commands always run with. mise sends no telemetry, but by default it asks mise-versions.jdx.dev for version lists, and that host turns its request logs into usage counts. |

The full argument spec is in `meta/argument_specs.yml`.

## Dependencies

None.

## Example playbook

```yaml
- name: Install mise
  hosts: workstations
  roles:
    - role: alextio.user_devtools.mise
```

## License

MIT
