# Project CLAUDE.md — Guide and Template

> This file is both a guide and a template. Each section explains what belongs there, followed by an example showing what a filled-in entry looks like. Use it as the starting point for a new project `CLAUDE.md`, or read individual sections to understand what each one should contain.

---

## About

*One sentence to a paragraph describing what the project is and what it does.*

**Example:**
> This project is a C++ utility library — reusable containers, threading primitives, and algorithm helpers shared across other projects. It is deployed by copying headers into the consuming project.

---

## Coding Guidelines

*Document language/project-specific conventions that are not obvious from the code itself. Focus on cases where the project diverges from standard library defaults or has strong preferences. Omit this section entirely if there is nothing project-specific to say.*

**Example:**
> - Prefer `Bytes` over `std::string` for all string data — it is the project's primary string type. Use `std::string` only when interfacing with external APIs that require it.
> - All public API functions must have a corresponding entry in the module's `.md` doc before the PR is merged.

---

## File Layout

*Provide a high-level overview of the project structure. Use a tree with brief one-line descriptions. Include `.md` documentation files in the tree so the navigation path is visible.*

**Example:**
```
project-root/
    CLAUDE.md                        - This file: project instructions for Claude
    architecture.md                  - Technical overview + component diagram (start here)
    build.sh                         - Builds and runs tests
    containers/
        Bytes.h                      - Binary-safe string type
        Bytes.md                     - API reference for Bytes.h
        alist.h                      - Python-style dynamic array
    utils/
        files.h                      - File I/O helpers
        algo.h                       - Algorithm utilities
    plans/                           - Active idea plan files (timestamped)
        done/                        - Implemented plan files moved here on completion
```

---

## architecture.md *(required)*

*Every project with a `CLAUDE.md` must also have an `architecture.md` — a one-page technical orientation doc, read before diving into module docs. It is a separate file (not a section of `CLAUDE.md`), because it answers a different question than the File Layout tree above: the tree shows where each piece lives on disk; `architecture.md` shows how the pieces relate — layers, boundaries, data/control flow.*

**Structure**, in this order:
1. A short intro (1–3 sentences): what the project is, for someone who has never seen it.
2. The `## Component diagram` — one Mermaid `graph` block showing the overall system, placed immediately after the intro. Diagram-first, not diagram-last: it's the fast orientation payload, and prose is the detail a reader drills into afterward.
3. Prose sections, one per major technical piece, explaining what's in the diagram. If a specific subsystem has internal structure too complex for the top-level diagram to show without becoming unreadable, add a second Mermaid diagram inline within that subsystem's own prose section (not at the top with the overall diagram) — a zoomed-in view, not a replacement for it.

**What belongs in the diagram** (keeps the file from rotting into a second `CLAUDE.md`, or drifting out of sync on every routine change):

- **Component test** — a component earns a place if removing it would change the *shape* of the system, not just its behavior: a distinct layer, a service boundary, a language/runtime split, an external dependency the whole project routes through. Not every file or folder.
- **Signature/method test** — include a function/method name or API signature only if it defines the *boundary* between two diagrammed components (an RPC surface, a plugin interface, a cross-component public API) — list names, not full parameter/type detail. Exclude anything internal to a single component. Practical test: *if you'd need this name to understand an edge in the diagram, it belongs; if you'd only need it to implement inside one node, it doesn't.*
- **Also include** — why a boundary exists when non-obvious (a design constraint, a future-proofing reason), and current state vs. not-yet-built pieces, so a reader doesn't assume every diagrammed box is live.
- **Exclude** — build/run instructions (that's Known Tasks' job), and anything that changes with routine feature work rather than structural change. If an ordinary bugfix would touch this file, the scope is too fine-grained.

**Example** (small illustrative case — a project with a CLI front end and a library core):
```mermaid
graph TB
    CLI["cli/ — argument parsing,<br/>calls Core.Run()"]
    Core["core/ — Core.Run(cfg) Result<br/>the library's public entry point"]
    Store["store/ — persistence layer<br/>(not built yet)"]

    CLI --> Core
    Core -.->|"planned"| Store

    classDef notBuilt stroke-dasharray: 5 5
    class Store notBuilt
```
> The CLI is a thin wrapper: all logic lives in `core/` so it can be reused by
> a future service front end. `Core.Run` is the one function that crosses that
> boundary — it's the only thing a CLI-side change needs to know about `core/`.
> The persistence layer isn't built yet; today runs are in-memory only.

**Keeping it current:** treated the same as any other doc under Documentation Management — update it when a plan or session changes a diagrammed component (add/remove/rename, or a boundary-defining signature changes). Wording tweaks inside a single module's own doc, or internal signature changes that don't cross a component boundary, do not require an update here.

---

## Module-doc diagrams *(optional, per module)*

*Unlike `architecture.md` (mandatory, always a separate file), an individual module doc may include its own Mermaid diagram, inline in that same `.md` file — only when the module has internal structure worth mapping: multiple internal sub-components/states/flows that interact (e.g. a directory service doc covering announce/lookup/auth-challenge/request-queue as connected states). A flat list of functions, or a single-purpose utility doc, does not qualify — skip the diagram and let the prose speak for itself.*

---

## Optimizations and Features *(required section in every module doc)*

*Every module `.md` doc must include a `## Optimizations and Features` section — a durable record of notable optimizations and features in that module, so a later refactor doesn't silently remove something intentional. Code that looks simplifiable to a casual reader (an odd branch, a manual loop instead of an idiomatic one, a parameter that looks unused) can be load-bearing — handling a specific performance case or a real caller's need. This section is where that context lives instead of being lost.*

**Scope is broad**: record any notable optimization or feature worth knowing about while working on the module — not only things at risk of accidental deletion. It reads more like a highlights/capabilities summary than a strict guardrail list, though guarding against silent removal is the main reason it exists.

**The header is always present**, even on a trivial module with nothing to record — note "None yet" rather than omitting the section. This keeps the section's location predictable for the pre-refactor check (see global `.claude/CLAUDE.md`'s Documentation Management section for that rule).

**Example:**
> ## Optimizations and Features
>
> - `slice()` uses a manual index loop instead of `std::copy` — avoids an extra bounds-check pass shown to cost ~8% in `BENCHMARK.md`'s slice benchmark.
> - The `cap` parameter on `reserve()` looks unused in the common path but is read by the SSO (small-string-optimization) branch — removing it silently breaks SSO sizing.

---

## Documentation Files

*List every `.md` documentation file in the project. Each entry must say what the module does and **when** it is relevant to read. Keep this list in sync with the actual files on disk — add entries when new docs are created, remove them when docs are deleted. List `architecture.md` first — it's the entry point before any other doc.*

**Example:**

### [architecture.md](architecture.md)

One-page technical orientation: component diagram plus prose on the main technical pieces and how they connect.
**Read when:** Getting oriented on the project, or wanting a one-page map before diving into a specific module doc below.

### [containers/Bytes.md](containers/Bytes.md)

Full API reference for `Bytes` and `BytesView` — constructors, slicing, search, and mutation methods.
**Read when:** Working with `Bytes.h` or any code that reads or writes byte strings.

---

## Non-Documentation Files *(optional)*

*If the project contains files that are **not** documentation (e.g. owner vision notes, planning scratchpads, ideas lists, session notes), list them here. This tells automated tools (e.g. `/consice-doc`) to skip them entirely. Omit this section if there are no such files.*

**Example:**
> - `ideas.md` — running list of future feature ideas, not tied to any module
> - `VISION.md` — product strategy notes for the owner

---

## Known Tasks

*Document recurring workflows as they emerge. Each task should list which documentation files to read first, then give step-by-step instructions. Add a task when you find yourself repeating the same sequence of steps.*

**Example:**

### Build and Run Tests

> Read: [containers/Bytes.md](containers/Bytes.md) if the test involves Bytes.

1. Run the build script from the project root:
   ```bash
   ./build.sh <test-name>
   ```
   This compiles `tests/<test-name>.cpp` → `bin/<test-name>`.

2. Run the binary:
   ```bash
   ./bin/<test-name>
   ```
