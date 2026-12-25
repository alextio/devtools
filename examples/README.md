# Examples

- `requirements.yml`: both collections.
- `basic-example.yml`: `gh`, with every other `user_devtools` role
  commented out, no sudo, on Linux or macOS, and the bash and zsh setup.
- `full-example.yml`: every role in both collections (`android_sdk` only
  on x86_64), and the bash and zsh setup. Where systemd isn't running,
  run it with `--skip-tags systemd`.

Both playbooks run on `localhost`. To set up another machine, change
`hosts:` and pass an inventory with `-i`. To run them, see
[Install](../README.md#install) in the repo README.
