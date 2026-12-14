#!/usr/bin/env bash
set -euo pipefail

repo_root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
tmp_dir=$(mktemp -d)
trap 'rm -rf "$tmp_dir"' EXIT

build="$repo_root/bin/ssh-config-build"
config="$repo_root/config/hosts.json"
expected="$repo_root/examples/ssh_config.expected"

"$build" --config "$config" --check
"$build" --config "$config" --output "$tmp_dir/ssh_config"
diff -u "$expected" "$tmp_dir/ssh_config"
"$build" --config "$config" --output "$tmp_dir/ssh_config" --dry-run > "$tmp_dir/dry_run"
diff -u "$expected" "$tmp_dir/dry_run"
"$build" --config "$config" --list-order > "$tmp_dir/order"
grep -qx 'base dns ops' "$tmp_dir/order"

"$build" --config "$config" --output "$tmp_dir/ssh_config"
cmp -s "$expected" "$tmp_dir/ssh_config"

star_line=$(grep -n '^Host \*$' "$tmp_dir/ssh_config" | cut -d: -f1)
resolver_line=$(grep -n '^Host resolver-a$' "$tmp_dir/ssh_config" | cut -d: -f1)
[ "$star_line" -lt "$resolver_line" ]

printf '%s\n' '{"include_order": ["missing"], "fragments": {}}' > "$tmp_dir/bad.json"
if "$build" --config "$tmp_dir/bad.json" --check > /dev/null 2>&1; then
    echo 'expected invalid config to fail' >&2
    exit 1
fi

echo 'tests passed'
