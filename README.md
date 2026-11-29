# MACSS

Modular Architecture for Comprehensive Software Solutions.

This repository is the root of the MACSS architecture ecosystem. It is not a
single runtime library. It is the parent project that organizes the
architecture, documentation, companion tooling, prompts, templates, and
automation assets around the ecosystem.

## What Lives Under MACSS

MACSS is the umbrella project for multiple development surfaces.

- Architecture documentation and ecosystem conventions
- The official `macss` companion CLI
- Project scaffolding and templates
- Reference content such as the books under `code/books`
- The lifecycle skills (`macss skill deploy`) and companion automation
- Ecosystem components such as `modular_api` and `macss-devops`

These components are the root product's building blocks, but none of them is the
root product. The root product is MACSS itself.

## Ecosystem Components

MACSS is the ecosystem root. The components below are independent, already
published, and live in sibling repositories. MACSS references them; it does not
vendor them.

### `modular_api` — runtime and SDKs

Monorepo of official SDKs for building modular, use-case-centric HTTP APIs, with
aligned implementations in Dart, TypeScript, and Python. Each endpoint maps to
one use case. Optional capabilities — health, metrics, OpenAPI, interactive
docs, and GraphQL — are official plugins mounted under a shared `basePath`.
GraphQL provides the optional CQRS query side; REST-only APIs remain first-class.

| Language | Package | Registry |
|---|---|---|
| Dart | `modular_api` | pub.dev |
| TypeScript | `@macss/modular-api` | npm |
| Python | `macss-modular-api` | PyPI |

The `macss api graphql ...` CLI surface operates on `modular_api` projects.

### `modular_agent` — agent runtime (planned)

The sibling of `modular_api`, for agents rather than APIs: scheduler, durable
state, thinking layer, memory, calendar, observability, and the agent's role
expressed as versioned configuration. Its CLI surface will be `macss agent ...`.

`agent` becomes the fifth canonical layer, with the same module parity the other
four already have — `db` / `api` / `app` / `cli` / `agent`, mirroring by name. An
agent module is a vertical slice through **tools, skill, memory, policy and
evals**, and extracting one produces another agent, the way extracting an API
module produces a microservice.

| Language | Package | Registry |
|---|---|---|
| Python | `macss-modular-agent` | PyPI |
| TypeScript | `@macss/modular-agent` | npm |

No Dart edition: the thinking-layer providers this depends on exist for Python
and TypeScript, and none exists for Dart.

**It does not exist yet, and that is deliberate.** It is being incubated in a
laboratory — `cacsi-dev/helper`, a helpdesk agent — and gets extracted when a
second agent demands it. Generalizing a framework from one case produces a
framework shaped like that case. See Stage 8 of the roadmap.

### `macss-devops` — PowerShell automation

Published PowerShell module for DevOps automation across development, testing,
CI/CD, and deployment: Flutter builds, declarative SQL Server packaging, Docker
stack deploys over SSH, GitHub issue creation, and `dev → main` merges, among
others.

```powershell
Install-Module macss-devops -Repository PSGallery -Scope CurrentUser
Import-Module macss-devops
Get-Command -Module macss-devops   # list available cmdlets
```


## Install

Prebuilt binaries are published for Linux x64 and Windows x64 only.

```text
# Windows (PowerShell)
irm https://macss.ccisne.dev/install.ps1 | iex

# Linux (bash)
curl -fsSL https://macss.ccisne.dev/install.sh | bash
```

Both scripts install to `%LOCALAPPDATA%\macss` or `~/.macss` and create the `ma`
alias beside `macss`. Later releases are installed with `macss upgrade`. To
build from source, see [`code/cli/README.md`](code/cli/README.md).

## CLI Naming Decision

The official command-line entry point for the ecosystem is `macss`, with **`ma`
as its official short alias**.

This means MACSS does not expose a separate primary CLI named `modular_api`,
`modular-api`, `modularapi`, or `mapi`. There is one CLI, reachable under two
names.

The naming model is:

- `macss` is the official ecosystem CLI, and the name documentation uses
- `ma` is the same binary under a shorter name, for daily typing — two letters,
  like `gh` or `iq`, and free of collisions with any standard Unix or Windows
  executable
- lifecycle and subsystem tooling lives under modules such as `macss project`,
  `macss requisition`, `macss specification` or `macss api`
- the grammar is `macss <module> <surface> <action>`: nouns for modules and
  surfaces, verbs only at the leaves

The installers create `ma` alongside `macss`: a symlink on Linux, a `ma.cmd`
shim on Windows that invokes the `macss.exe` sitting next to it rather than
resolving through `PATH`.

## Commands

The command tree is modular: global commands have ecosystem-wide meaning, and
modules group the commands of one subsystem or lifecycle stage. Verbs appear
only at the leaves. `macss help` lists every route, queries apart from commands.

Global commands: `doctor`, `upgrade`, `uninstall`, `version`.

| Module | Commands |
|---|---|
| `project` | `create`, `check`, `adopt` |
| `requisition` | `new`, `activate`, `publish`, `list`, `prune`, `check`, `export-template` |
| `specification` | `new`, `publish`, `check` |
| `dor` | `check` |
| `delivery` | `new`, `publish`, `check` |
| `verification` | `new`, `publish`, `check` |
| `dod` | `check` |
| `api` | `graphql compile` |
| `skill` | deploys the lifecycle skills to AI coding hosts (`deploy`, `list`, `remove`, `doctor`, `validate`) |

The lifecycle modules follow the order a piece of work travels:

```text
requisition -> specification -> Definition of Ready (dor)
            -> delivery -> verification -> Definition of Done (dod)
```

A requisition records the request. A specification adds the contract, and
`dor check` decides whether the work is ready to start. A delivery carries the
implementation to a pull request, and a verification takes the responsible human
through every acceptance criterion. `dod check` decides whether the work is
done. Each stage publishes its reasoning on the GitHub issue
([ADR 0003](docs/adr/0003-macss-owns-the-software-lifecycle.md)).

Examples:

```text
macss project create --path=. --lang en --apply
macss project check
macss requisition new --apply <slug>
macss requisition publish --plan
macss requisition publish --apply
macss specification check
macss dor check
macss dod check
macss skill deploy --apply
macss doctor
macss api graphql compile --apply

ma project check              # the alias resolves to the same binary
```

Every command that changes something takes `--plan` or `--apply`, and neither is
a default — a bare invocation is an error that asks you to choose. `--plan`
writes a plan file under `.macss/plans/` and touches nothing else; `--apply`
shows the same plan and asks before writing. Add `--autoapprove` to `--apply`
where nobody is at the keyboard. Commands that only read — `check`, `list`,
`doctor`, `version` — take neither
([ADR 0007](docs/adr/0007-plan-and-apply-are-mandatory-for-every-mutating-command.md)).

`macss api graphql compile` operates on `modular_api` projects. In CI/CD,
GraphQL artifact compilation runs through this surface, preserving one ecosystem
entry point.

The roadmap keeps `app`, `db` and `ai` modules as open items; none is registered
today ([docs/roadmap.md](docs/roadmap.md)). How the tree is layered, and how
queries differ from commands, is in [docs/architecture.md](docs/architecture.md).

## The Premise It Rests On

MACSS is an architecture **and** an engineering methodology, and the methodology
rests on one premise stated in two directions:

- **Complete context to the agent** — the repository is written to be read by
  one, so that a single reading yields the whole ([ADR 0005](docs/adr/0005-complete-context-human-accountability.md)).
- **Complete information back to the human** — explicit, and carrying its own
  means of verification, so that a person can hold several pieces of work at
  once ([ADR 0010](docs/adr/0010-complete-information-is-what-makes-accountability-scale.md)).

The second is why the lifecycle methods ask what they ask. A human answers for
what an agent produced; what makes that answerable at more than one thing at a
time is that each confirmation costs seconds rather than reconstruction.
