# alextio.sudo_devtools.user_linger

Let users' systemd user services run without a login.

By default systemd starts a user's services when they log in and stops
them when they log out. With lingering on (`loginctl enable-linger`),
they start at boot and keep running: what the services from
`alextio.user_devtools` (`t3code_service`, `orca_service`) need on a
server nobody logs in to.

## Requirements

- Linux with systemd-logind.
- systemd running. Every task is tagged `systemd`: where systemd isn't
  running (most containers), `--skip-tags systemd` skips the role.
  Without it, the role stops at its first task and says so.
- Root: run the play with `become: true`.
- The users exist.

## Role variables

| Variable | Default | Description |
|----------|---------|-------------|
| `user_linger_enabled` | `[]` | Users to turn lingering on for. |
| `user_linger_disabled` | `[]` | Users to turn lingering off for. |

The full argument spec is in `meta/argument_specs.yml`.

## Dependencies

None.

## Example playbook

```yaml
- hosts: dev_servers
  become: true
  roles:
    - role: alextio.sudo_devtools.user_linger
      vars:
        user_linger_enabled: ["{{ ansible_user }}"]
```

## License

MIT
