# ssh-config-composer

## Context
OpenSSH reads a single client configuration, while teams often keep host fragments in separate inventories. This utility composes those fragments into one deterministic file. The merge model is intentionally narrow: an explicit `include_order` controls precedence, and each fragment contributes host blocks in declaration order.

## Behaviour
- `include_order` is required and must name existing fragments.
- Defaults are emitted once in a `Host *` block before any fragment host.
- Host keys are rendered in a fixed order: `HostName`, `User`, `Port`, `IdentityFile`, then raw `options`.
- Later fragments do not rewrite earlier host blocks; duplicate patterns remain visible for review.
- Unknown top-level keys are ignored by the renderer, but malformed JSON is rejected.
- Output is written atomically when `--output` is used.

## Usage
```sh
bin/ssh-config-build --config config/hosts.json --check
bin/ssh-config-build --config config/hosts.json --output ~/.ssh/config.generated
bin/ssh-config-build --config config/hosts.json --dry-run
```

The include order can be inspected without rendering:

```sh
bin/ssh-config-build --list-order
```

## Caveats
- The tool does not edit `~/.ssh/config`; include the generated file from your client config.
- `Match` blocks and `Host` negation patterns are passed through as plain strings.
- Option values are not shell-expanded; `~` is left for OpenSSH to interpret.

## Tests
```sh
tests/run-tests.sh
```
