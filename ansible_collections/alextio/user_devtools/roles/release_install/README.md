# alextio.user_devtools.release_install

Install a pinned, checksum-verified release file.

Downloads one release file, checks its sha256 and unpacks it into
`release_install_root/<name>/<version>`. Puts the release's commands in
`release_install_bin_dir`: as symlinks, or as wrapper scripts when
`release_install_environment` is set. Writes bash completion files and
removes older versions it installed. Needs no sudo.

The other release roles of this collection import it. Use it directly for a
tool the collection has no role for.

## Requirements

- Linux or macOS. Archives are unpacked with the host's Python, so no `tar`,
  `unzip` or `xz` is needed.
- No `become`: run the play as the user who gets the tool.

## Role variables

| Variable | Default | Description |
|----------|---------|-------------|
| `release_install_name` | required | Folder name under release_install_root, usually the tool's name. |
| `release_install_version` | required | Version folder name. A new value means a new install. |
| `release_install_url` | required | The release file to download. |
| `release_install_sha256` | required | The file's sha256. The download fails if it doesn't match, after two retries. |
| `release_install_format` | `"auto"` | How to unpack the file. auto reads the URL's extension. |
| `release_install_file` | `"{{ release_install_name }}"` | For a bare binary, the name it's saved as. Defaults to release_install_name. |
| `release_install_links` | `{}` | Command name -> path inside the version folder. |
| `release_install_completion` | `{}` | Command name -> list of arguments that print its bash completion. |
| `release_install_environment` | `{}` | Environment for every run of the commands, written into wrapper scripts. |
| `release_install_root` | `"{{ ansible_facts['env']['HOME'] }}/.local/opt"` | Where versions are installed. Defaults to ~/.local/opt. |
| `release_install_bin_dir` | `"{{ ansible_facts['env']['HOME'] }}/.local/bin"` | Where the commands go. Defaults to ~/.local/bin. |
| `release_install_completion_dir` | `"{{ ansible_facts['env']['HOME'] }}/.local/share/bash-completion/completions"` | Where bash completion files go. |

The full argument spec is in `meta/argument_specs.yml`.

## Dependencies

None.

## Example playbook

```yaml
- name: Install kind from its release file
  hosts: workstations
  roles:
    - role: alextio.user_devtools.release_install
      vars:
        release_install_name: kind
        release_install_version: "0.33.0"
        release_install_url: https://github.com/kubernetes-sigs/kind/releases/download/v0.33.0/kind-linux-amd64
        release_install_sha256: aee6151561422756b764a4ae28e7f44cda5af5a9eead3cc9985112b1de8d8e0d
        release_install_links: {kind: kind}
        release_install_completion: {kind: [completion, bash]}
```

## License

MIT
