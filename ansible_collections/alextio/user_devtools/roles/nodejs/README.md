# alextio.user_devtools.nodejs

Install nvm, Node.js and global npm packages.

Installs nvm from its pinned, checksum-verified install script (without
touching rc files), the Node.js versions in `nodejs_versions` and the global
npm packages in `nodejs_npm_packages`. Writes `~/.config/shell.d/nvm.sh`,
which loads nvm in interactive shells.

## Requirements

- Linux or macOS, with `bash`, `curl` and `git`.
- On Linux, `libatomic.so.1`, which Node.js's binaries load: `libatomic`
  on RHEL (often missing on minimal hosts), `libatomic1` on Debian and
  Ubuntu. Installing it needs root; the role stops with the command if it's
  missing.
- No `become`: run the play as the user who gets the tool.

## Role variables

| Variable | Default | Description |
|----------|---------|-------------|
| `nodejs_nvm_version` | `"0.40.3"` | nvm release. |
| `nodejs_nvm_sha256` | checksums of the pinned version | sha256 of nvm's install.sh, under the key any. |
| `nodejs_versions` | `["lts/*"]` | Node.js versions for nvm install. |
| `nodejs_default_version` | `"lts/*"` | nvm's default alias. |
| `nodejs_npm_packages` | `[]` | Global npm packages for the default Node.js. None by default. |
| `nodejs_privacy_env` | `{}` | Empty; Node.js and npm have no telemetry. |

The full argument spec is in `meta/argument_specs.yml`.

## Dependencies

None.

## Example playbook

```yaml
- name: Install nvm, Node.js and global npm packages
  hosts: workstations
  roles:
    - role: alextio.user_devtools.nodejs
      vars:
        nodejs_npm_packages: [typescript]
```

## License

MIT
