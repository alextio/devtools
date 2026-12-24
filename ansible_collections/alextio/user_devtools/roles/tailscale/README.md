# alextio.user_devtools.tailscale

Install Tailscale and optionally run its daemon as a service, without root.

Downloads the pinned static release for the host's platform, checks its
sha256, unpacks it under `~/.local/opt/tailscale/<version>` and puts a
`tailscale` wrapper in `~/.local/bin`. Uses
`alextio.user_devtools.release_install`. The wrapper talks to a daemon whose
socket is `~/.local/share/tailscale/tailscaled.sock`, not to a system-wide
one, and comes before a system `tailscale` on PATH.

With `tailscale_service: true` it runs `tailscaled` as the systemd user
service `tailscaled.service`. It then logs in with `tailscale_authkey`, or
prints the `tailscale up` command to run by hand. Later runs apply changed
`tailscale_up_args` with `tailscale set` and never log in again.

The daemon uses userspace networking, so it needs no root and no tun
device. The host is reachable over Tailscale SSH (as this user) and
`tailscale serve`, but its programs can't open connections into the tailnet.
Subnet routers and exit nodes for a whole network are better served by
Tailscale's own packages.

Without systemd (most containers), leave the service off and start the
daemon yourself, with log uploads turned off:

```sh
TS_NO_LOGS_NO_SUPPORT=true ~/.local/opt/tailscale/<version>/tailscale_<version>_<arch>/tailscaled \
  --tun=userspace-networking \
  --statedir="$HOME/.local/share/tailscale" \
  --socket="$HOME/.local/share/tailscale/tailscaled.sock"
```

`~/.local/share/tailscale` holds the node key: whoever copies it is this
node.

## Requirements

- Linux, on x86_64 or aarch64.
- For the service: lingering on for the user (`sudo loginctl enable-linger
  <user>`), so it keeps running after logout.
- No `become`: run the play as the user who gets the tool.

## Role variables

| Variable | Default | Description |
|----------|---------|-------------|
| `tailscale_version` | `"1.106.4"` | Release to install. |
| `tailscale_sha256` | checksums of the pinned version | sha256 of the static release per `<system>_<architecture>`. |
| `tailscale_service` | `false` | Run tailscaled as a systemd user service and log in. |
| `tailscale_authkey` | `""` | Auth key to log in with; empty to log in by hand. Keep it in a vault. |
| `tailscale_up_args` | `[]` | Flags for `tailscale up` at login and `tailscale set` after that. |
| `tailscale_privacy_env` | `{"TS_NO_LOGS_NO_SUPPORT": "true"}` | The service's environment; turns log uploads off. |

The full argument spec is in `meta/argument_specs.yml`.

## Dependencies

None.

## Example playbook

```yaml
- name: Install Tailscale
  hosts: workstations
  roles:
    - role: alextio.user_devtools.tailscale
      vars:
        tailscale_service: true
        tailscale_up_args: [--hostname=devbox, --ssh]
```

## License

MIT
