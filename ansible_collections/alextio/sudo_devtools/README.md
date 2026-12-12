# alextio.sudo_devtools

Ansible roles that set up development machines where it takes root:
memory protection and other system settings. The roles that install
tools for one user, without root, are in
[`alextio.user_devtools`](https://galaxy.ansible.com/ui/repo/published/alextio/user_devtools/).

## Install

From [Ansible Galaxy](https://galaxy.ansible.com/ui/repo/published/alextio/sudo_devtools/):

```sh
ansible-galaxy collection install alextio.sudo_devtools
```

Or in `requirements.yml`:

```yaml
collections:
  - name: alextio.sudo_devtools
```

## Use

Every role needs root: run the play with `become: true`.

```yaml
- hosts: dev_servers
  become: true
  roles:
    - role: alextio.sudo_devtools.memory_guard
```

## Roles

| Role | What it does |
|------|--------------|
| [`memory_guard`](roles/memory_guard) | Swap on zram and earlyoom, so a host without swap kills the biggest process instead of freezing |

## Defaults

- **Debian and Ubuntu** (apt, systemd).
- **Inside a container, nothing that belongs to the host.** A role that
  changes the kernel (sysctls, modules) writes its files but doesn't
  apply them, so tests in containers can't change the machine running
  them.
- Anything that is a preference defaults to empty or to the
  distribution's own default.

## License

MIT. See [LICENSE](LICENSE).
