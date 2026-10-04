# nonlocally Homebrew tap

Homebrew formula for [COM8](https://github.com/nonlocally/com8): persistent agent
identities, messaging, and execution.

```sh
brew install nonlocally/tap/com8
com8 setup
com8 doctor
```

Guided setup offers missing software for the clients and optional features you
select, shows the plan, and asks before applying it. Provider login is separate.
The terminal shortcuts work from zsh or Bash without changing your interactive
shell. After setup, ask your coding agent to create peers and coordinate work;
its COM8 skills and tools perform the operations.

Client authentication, service setup and optional profiles are separate from
formula installation. Upgrading the formula requires explicit activation with
its `com8 update`; remove owned integrations before uninstalling the formula.
See the [installation guide](https://github.com/nonlocally/com8/blob/v0.6.0/docs/INSTALL.md#homebrew)
for the exact order.

The formula was previously named `homi`. `formula_renames.json` points
`brew install nonlocally/tap/homi` and `brew upgrade homi` at `com8`. The `com8`
command replaces `homi`; an existing HOMI installation is not migrated
automatically. The installation guide describes the upgrade order.

MIT licensed.
