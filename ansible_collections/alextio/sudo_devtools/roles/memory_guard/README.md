# alextio.sudo_devtools.memory_guard

Keep a host without swap from freezing when memory runs out.

Without swap, a Linux host that runs out of memory often doesn't
OOM-kill anything for minutes: the kernel keeps evicting file pages and
the machine stops responding. This role sets up two things:

- **Swap on zram**: compressed swap in RAM, from zram-generator
  (`systemd-zram-generator` on Debian and Ubuntu, `zram-generator` on
  RHEL; half the RAM, at most 8 GiB, zstd). Idle pages compress to a
  third or so, which leaves more room before memory runs out. While zram is on,
  `/etc/sysctl.d/99-memory-guard.conf` tunes swapping for it.
- **earlyoom**: kills the process with the highest `oom_score` once
  available memory and free swap are both below 10%, before the machine
  starts thrashing. Name processes to kill first (`--prefer`) or last
  (`--avoid`).

In a container (Molecule, LXC), the role writes the zram and sysctl
settings but doesn't apply them: containers can't load zram, and `vm.*`
sysctls belong to the host.

## Requirements

- Debian 12+ or Ubuntu 22.04+ (apt), or RHEL 9 or newer (dnf) and its
  rebuilds, such as Rocky Linux and AlmaLinux.
- On RHEL, for earlyoom: EPEL enabled. earlyoom is only in EPEL there,
  and the role adds no repositories. Without EPEL the role stops and
  says so; set `memory_guard_earlyoom_enabled: false` to go without
  earlyoom. To enable EPEL:
  - Rocky Linux and AlmaLinux: `dnf install epel-release`.
  - RHEL: see [EPEL's guide](https://docs.fedoraproject.org/en-US/epel/)
    (on RHEL it goes with the CodeReady Builder repository).
- On RHEL, for zram: zram-generator 1.0 or newer, which reads the
  `zram-size` expression. RHEL 9.0 to 9.7 ship 0.3.2, which ignores it:
  the role stops on that version and says so. RHEL 9.8 and 10 ship 1.1.2.
- systemd running. Every task is tagged `systemd`: where systemd isn't
  running (most containers), `--skip-tags systemd` skips the role.
  Without it, the role stops at its first task and says so.
- Root: run the play with `become: true`.
- Not alongside another zram setup (`zram-tools`, `zram-config`): remove
  it first.

## Role variables

| Variable | Default | Description |
|----------|---------|-------------|
| `memory_guard_zram_enabled` | `true` | Set up swap on zram. `false` removes the role's zram and sysctl settings. |
| `memory_guard_zram_size` | `"min(ram / 2, 8192)"` | zram-generator size expression; `ram` is the RAM size in MiB. |
| `memory_guard_zram_algorithm` | `zstd` | Compression algorithm. |
| `memory_guard_zram_priority` | `100` | Swap priority, above any disk swap. |
| `memory_guard_zram_sysctl` | see `defaults/main.yml` | Kernel settings applied while zram is on (`vm.swappiness: 180`, `vm.page-cluster: 0`, ...). |
| `memory_guard_earlyoom_enabled` | `true` | Install and run earlyoom. `false` stops and disables it. |
| `memory_guard_earlyoom_mem_percent` | `10` | Act when available memory is below this percentage... |
| `memory_guard_earlyoom_swap_percent` | `10` | ...and free swap is below this one. |
| `memory_guard_earlyoom_prefer` | `""` | Regex of process names to kill first. |
| `memory_guard_earlyoom_avoid` | `""` | Regex of process names to kill last. |
| `memory_guard_earlyoom_extra_args` | `[]` | More earlyoom flags, one per item. |

The regexes and extra flags can't contain spaces or quotes: systemd splits
`EARLYOOM_ARGS` at whitespace. The role checks this.

The full argument spec is in `meta/argument_specs.yml`.

## Dependencies

None.

## Example playbook

```yaml
- hosts: dev_servers
  become: true
  roles:
    - role: alextio.sudo_devtools.memory_guard
      vars:
        # Kill a runaway build before an editor or a shell.
        memory_guard_earlyoom_prefer: (^|/)(node|tsc|cc1plus|rustc|ld)$
        memory_guard_earlyoom_avoid: ^(sshd|systemd|systemd-journal)$
```

On Rocky Linux or AlmaLinux, with EPEL enabled first:

```yaml
- hosts: rhel_servers
  become: true
  pre_tasks:
    - name: Enable EPEL
      ansible.builtin.dnf:
        name: epel-release
  roles:
    - role: alextio.sudo_devtools.memory_guard
```

## License

MIT
