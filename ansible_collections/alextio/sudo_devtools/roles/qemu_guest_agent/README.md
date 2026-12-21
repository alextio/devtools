# alextio.sudo_devtools.qemu_guest_agent

Install and start the QEMU guest agent in a VM.

The agent lets the hypervisor (Proxmox, libvirt) read the VM's IP
addresses, freeze its filesystems for consistent backups, and shut it
down cleanly. The role installs `qemu-guest-agent` and starts it when the
VM has the agent's virtio port, which the hypervisor adds when the guest
agent option is on (Proxmox: the VM's Options, QEMU Guest Agent; it takes
a VM restart). Without the port the role only installs the agent, and
udev starts it once the port appears.

On RHEL, the package's `/etc/sysconfig/qemu-ga` blocks some commands by
default: running programs in the guest (`guest-exec`) and reading or
writing its files (`guest-file-*`). What Proxmox and libvirt use (IP
addresses, freezing filesystems, shutdown) works. The role leaves that
file as RHEL ships it; to allow more, edit its `FILTER_RPC_ARGS`.

## Requirements

- Debian, Ubuntu, or RHEL 9 or newer (and its rebuilds, such as Rocky
  Linux and AlmaLinux).
- systemd running. Every task is tagged `systemd`: where systemd isn't
  running (most containers), `--skip-tags systemd` skips the role.
  Without it, the role stops at its first task and says so.
- Root: run the play with `become: true`.

## Role variables

None.

## Dependencies

None.

## Example playbook

```yaml
- hosts: proxmox_vms
  become: true
  roles:
    - role: alextio.sudo_devtools.qemu_guest_agent
```

## License

MIT
