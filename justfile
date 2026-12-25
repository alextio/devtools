# Short commands for this repo. Each recipe is a plain command with
# standard flags, so the raw command always works too. The collections
# are in ansible_collections/alextio/<collection>/.

collections := "ansible_collections/alextio"

# Show the recipes
default:
    @just --list

# Install Molecule's collections (molecule/requirements.yml) into .ansible/
deps:
    ansible-galaxy collection install -r molecule/requirements.yml -p .ansible/collections

# yamllint and ansible-lint over every collection, as CI's lint job runs them
lint:
    yamllint --strict .
    ansible-lint

# Test a role in Docker: just molecule user_devtools pnpm. On a Mac, the `macos` scenario runs without Docker.
molecule collection role scenario="default":
    cd {{collections}}/{{collection}}/roles/{{role}} && molecule -c {{justfile_directory()}}/molecule/{{ if scenario == "macos" { "macos.yml" } else { "base.yml" } }} test -s {{scenario}}

# Update a release tool and its checksums: just bump helm 3.22.1
bump role version="" prefix="":
    scripts/bump-release.sh {{role}} {{version}} {{prefix}}

# Build a collection's tarball into .ansible/build, as CI's build job does
build collection="user_devtools":
    ansible-galaxy collection build --force --output-path .ansible/build {{collections}}/{{collection}}
