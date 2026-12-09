# nonlocally Homebrew tap

Homebrew formulae for nonlocally tools:

- **`com8`** — [COM8](https://github.com/nonlocally/com8): persistent agent identities, messaging, and execution.
- **`nlprop`** — [Propagator](https://docs.nonlocally.org/propagator/) compute CLI (`nlprop`, `nlprop-api`, `save-compute-key`) packaged from [`nonlocally/agent-plugins`](https://github.com/nonlocally/agent-plugins) with zero pip/venv dependencies.

## `com8`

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

## `nlprop`

Zero-dependency Python 3 stdlib CLI for submitting and monitoring ephemeral GPU
and CPU compute jobs on [Nonlocally Propagator](https://docs.nonlocally.org/propagator/).
Installs `nlprop`, `nlprop-api`, and `save-compute-key` from the public
[`nonlocally/agent-plugins`](https://github.com/nonlocally/agent-plugins)
repository.

```sh
brew install nonlocally/tap/nlprop
```

Create a self-serve Propagator compute API key (`nlprop_...`) at
[propagator.nonlocally.org](https://propagator.nonlocally.org), save it from
stdin (mode `0600` at `~/.config/nonlocally/propagator-key`), and check fleet
capacity:

```sh
pbpaste | save-compute-key
# or interactively (hidden prompt):
nlprop login --url https://propagator.nonlocally.org

nlprop-api GET /v1/whoami
nlprop fleet
nlprop images
```

To install the latest commit from `nonlocally/agent-plugins` `main` before a
tagged release is published:

```sh
brew install --HEAD nonlocally/tap/nlprop
```

See the [Propagator documentation](https://docs.nonlocally.org/propagator/) for
backends, data classification guardrails, and job submission examples.

MIT licensed.
