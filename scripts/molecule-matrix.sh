#!/usr/bin/env bash
# Usage: scripts/molecule-matrix.sh [<base>]
#
# Prints the Molecule scenarios CI should run, as a JSON array of
# {collection, role, scenario, distro, runner, config}: one entry per distro
# the collection supports (MOLECULE_DISTRO in molecule/base.yml), or a single
# one on a Mac for a scenario named `macos`. runner is the GitHub runner, config
# the shared settings in molecule/. Explains its choice on stderr.
#
# With no <base>, every scenario. With a <base> commit, only the scenarios
# of roles changed since <base> (files other than *.md under
# ansible_collections/alextio/<collection>/roles/<role>/), plus every role
# that refers to a changed role by full name, transitively (release_install
# changes test every release role). A change to the shared test setup runs
# everything.
set -euo pipefail
cd "$(dirname "$0")/.."

root=ansible_collections/alextio
# Files every scenario depends on.
shared='^(molecule/|ansible\.cfg$|\.github/workflows/ci\.yml$|scripts/molecule-matrix\.sh$)'

declare -A selected=()
# The distros each collection's scenarios run on.
declare -A distros=([user_devtools]="debian13 rockylinux9" [sudo_devtools]="debian13 rockylinux9")
macos_runner=macos-15

select_all() {
  local dir
  for dir in "$root"/*/roles/*/; do
    dir=${dir%/}
    selected[$dir]=1
  done
}

if [[ $# -eq 0 ]]; then
  echo "molecule-matrix: no base commit, running every scenario" >&2
  select_all
else
  base=$1
  changed=$(git diff --name-only "$base"...HEAD)
  if shared_hits=$(grep -E "$shared" <<< "$changed"); then
    echo "molecule-matrix: shared test setup changed, running every scenario:" >&2
    while IFS= read -r f; do echo "  $f"; done <<< "$shared_hits" >&2
    select_all
  else
    while IFS= read -r f; do
      [[ $f == "$root"/*/roles/*/* && $f != *.md ]] || continue
      IFS=/ read -r _ _ collection _ role _ <<< "$f"
      dir=$root/$collection/roles/$role
      # A role removed by the change has nothing left to test.
      [[ -d $dir ]] || continue
      [[ -v selected[$dir] ]] || echo "molecule-matrix: $collection.$role changed" >&2
      selected[$dir]=1
    done <<< "$changed"

    # Add roles that refer to a selected role, until nothing new comes in.
    grown=1
    while ((grown)); do
      grown=0
      for dir in "${!selected[@]}"; do
        IFS=/ read -r _ _ collection _ role <<< "$dir"
        fqcn="alextio\\.$collection\\.$role\\b"
        while IFS= read -r user; do
          [[ -n $user && ! -v selected[$user] ]] || continue
          IFS=/ read -r _ _ user_collection _ user_role <<< "$user"
          echo "molecule-matrix: $user_collection.$user_role uses $collection.$role" >&2
          selected[$user]=1
          grown=1
        done < <(grep -rlE --exclude='*.md' "$fqcn" "$root"/*/roles/ 2>/dev/null \
          | sed -E "s#^($root/[^/]+/roles/[^/]+)/.*#\\1#" | sort -u)
      done
    done
  fi
fi

for dir in "${!selected[@]}"; do
  for f in "$dir"/molecule/*/molecule.yml; do
    [[ -f $f ]] || continue
    IFS=/ read -r _ _ collection _ role _ scenario _ <<< "$f"
    runner=ubuntu-latest config=base.yml scenario_distros=${distros[$collection]:-debian13}
    if [[ $scenario == macos ]]; then
      runner=$macos_runner config=macos.yml scenario_distros=$macos_runner
    fi
    for distro in $scenario_distros; do
      jq -cn --arg collection "$collection" --arg role "$role" --arg scenario "$scenario" \
        --arg distro "$distro" --arg runner "$runner" --arg config "$config" \
        '{collection: $collection, role: $role, scenario: $scenario, distro: $distro, runner: $runner, config: $config}'
    done
  done
done | jq -cs 'sort_by(.collection, .role, .scenario, .distro)'
