# Matt Pocock's skills (outside skills)

All 27 skills of github.com/mattpocock/skills (plugin `mattpocock-skills` 1.3.2,
commit de544d8, MIT), brought in 2026-12-10: 17 copied unchanged, and 10 fused
into 9 skills with the kit where his skill and a kit command did the same job.
Each folder's
`agents/` subfolder (OpenAI Codex metadata, unused by Claude Code) is left out.
Every file was read in full first: nothing sends data anywhere, and the two
scripts (`wizard/template.sh`, `diagnosing-bugs/scripts/hitl-loop.template.sh`)
are templates a person runs on their own machine.

## Copied unchanged

- From his video "5 Claude Code skills I use every single day": `grill-me`,
  `grill-with-docs`, `to-spec`, `to-tickets`, `tdd`,
  `improve-codebase-architecture`.
- Helpers those call: `grilling`, `domain-modeling`, `codebase-design`,
  `setup-matt-pocock-skills` (need not run: the global rules' `## Agent skills`
  already configures the tracker as plan files in `plans/`).
- Standalone: `diagnosing-bugs`, `prototype`, `research`, `teach`,
  `to-questionnaire`, `writing-for-agents`, `wizard`.

## Fused with the kit

Matt's name kept, so his skills' Skill-tool calls land on the fused one. Each
opens with a line saying what it was fused from.

| Skill | Matt's | The kit's |
|---|---|---|
| `implement` | `implement` + `implement-spec` | `/execute` (lanes, verifier, mutation, commits) |
| `code-review` | `code-review` | `/execute`'s reviewer (I4, I5, O5) |
| `retro` | `retro` | `/debrief`, now a pointer to it |
| `handoff` | `handoff` | `/next-prompt`, now a pointer to it |
| `triage` | `triage` (its AGENT-BRIEF.md and OUT-OF-SCOPE.md unchanged) | `ideas.md`, plan `Status:` lines, VISION's Non-Goals |
| `wayfinder` | `wayfinder` | `plans/maps/`, `to-spec`, `/vision`, `/roadmap` |
| `pr` | `pr` (CREDITS.md unchanged) | plan files, `/status`'s "say what is not verified" |
| `ask-matt` | `ask-matt` (PHASE-BOUNDARIES.md unchanged) | every kit command |
| `wait-what` | `wait-what` | `/explain-100-words` |

`implement-spec` has no folder of its own: it is the whole-plan half of
`implement`.

## Not taken

His `in-progress/` and `misc/` folders, which are not in the plugin.

## Updating

Copied rather than enabled as a plugin, so cloud sessions and every machine get
them from the repo; installing the plugin as well lists each skill twice.
Before updating, read the new version in full again. Copy the unchanged ones
over; for a fused one, read what changed upstream and fold it into the fused
file by hand.

## License

MIT License

Copyright (c) 2026 Matt Pocock

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
