# Vendored source

Applies to every Obsidian skill in this directory family: `defuddle`, `json-canvas`,
`knap`, `obsidian-bases`, `obsidian-cli`, `obsidian-headless`, `obsidian-markdown`.
Each directory carries its own copy of this file and of `LICENSE`.

- Upstream: https://github.com/obsidianmd/obsidian-skills (`plugins/obsidian/skills/`)
- Release: plugin v1.2.4
- Commit: 43d0e1faa2c671b07264cfd5e2406d6f5745eba5
- Imported: 2026-12-14
- License: MIT (see [LICENSE](LICENSE))

Audited before import: no bundled scripts and no network fetches beyond the documented
`defuddle`/`knap`/`ob` CLIs. `defuddle`, `obsidian-cli` and `obsidian-headless` also tell
the agent to treat fetched or vault content as data. Copied unmodified.

Update by reviewing and copying a newer upstream release's `plugins/obsidian/skills/*`.
