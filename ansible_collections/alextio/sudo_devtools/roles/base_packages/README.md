# alextio.sudo_devtools.base_packages

Install and remove system packages: the ones a machine needs before the
per-user tools (`alextio.user_devtools`) go on it. The role uses apt on
Debian and Ubuntu, and dnf on RHEL, so list the names of the host's
package manager.

## Requirements

- Debian, Ubuntu, or RHEL 9 or newer (and its rebuilds, such as Rocky
  Linux and AlmaLinux).
- Facts (`gather_facts`, on by default).
- Root: run the play with `become: true`.

## Role variables

| Variable | Default | Description |
|----------|---------|-------------|
| `base_packages_install` | `[]` | Packages to install. |
| `base_packages_remove` | `[]` | Packages to remove (not purge). |
| `base_packages_cache_valid_time` | `3600` | Seconds the apt cache stays fresh before the role updates it. apt only: dnf refreshes its metadata on its own. |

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

On RHEL, with dnf's names:

```yaml
- hosts: rhel_servers
  become: true
  roles:
    - role: alextio.sudo_devtools.base_packages
      vars:
        base_packages_install: [gcc, make, jq, unzip, libatomic]
```

## License

MIT
