# devtools

Ansible collections for setting up development machines, each published
to [Ansible Galaxy](https://galaxy.ansible.com/ui/namespaces/alextio/) on
its own:

| Collection | What it does |
|------------|--------------|
| [`alextio.user_devtools`](ansible_collections/alextio/user_devtools/) | Installs developer tools for one user, without sudo, from pinned and checksum-verified release files |
| [`alextio.sudo_devtools`](ansible_collections/alextio/sudo_devtools/) | Sets up the machine where it takes root: memory protection and other system settings |

Install a collection from Galaxy:

```sh
ansible-galaxy collection install alextio.user_devtools
ansible-galaxy collection install alextio.sudo_devtools
```

Working on this repo (layout, rules, tests, releases):
[AGENTS.md](AGENTS.md).

## License

MIT. See [LICENSE](LICENSE).
