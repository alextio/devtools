# alextio.sudo_devtools.base_packages

Install and remove apt packages: the system packages a machine needs
before the per-user tools (`alextio.user_devtools`) go on it.

## Requirements

- Debian or Ubuntu.
- Root: run the play with `become: true`.

## Role variables

| Variable | Default | Description |
|----------|---------|-------------|
| `base_packages_install` | `[]` | Packages to install. |
| `base_packages_remove` | `[]` | Packages to remove (not purge). |
| `base_packages_cache_valid_time` | `3600` | Seconds the apt cache stays fresh before the role updates it. |

The full argument spec is in `meta/argument_specs.yml`.

## Dependencies

None.

## Example playbook

```yaml
- hosts: dev_servers
  become: true
  roles:
    - role: alextio.sudo_devtools.base_packages
      vars:
        base_packages_install: [build-essential, curl, git, jq, unzip]
        base_packages_remove: [nano]
```

## License

MIT
