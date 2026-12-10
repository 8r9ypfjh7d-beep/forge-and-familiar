# Matt Pocock's skills (outside skills)

Eleven skills from github.com/mattpocock/skills (plugin `mattpocock-skills` 1.3.1,
MIT), copied unchanged on 2026-12-10 except that each folder's `agents/`
subfolder (OpenAI Codex metadata, unused by Claude Code) was left out.

- From the video "5 Claude Code skills I use every single day": `grill-me`,
  `grill-with-docs`, `to-spec` (was write-a-prd), `to-tickets` (was
  prd-to-issues), `tdd`, `improve-codebase-architecture`.
- Helpers those call: `grilling`, `domain-modeling`, `codebase-design`,
  `setup-matt-pocock-skills`. Plus `handoff`, which the global rules name.
- The setup they expect is done in the global rules (`## Agent skills`):
  trackers are plan files in `plans/`, so `setup-matt-pocock-skills` need not run.
- Copied rather than enabled as a plugin, so cloud sessions and every machine
  get them from the repo. Installing the plugin as well lists each skill twice.
- Before updating: read the new version in full again.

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
