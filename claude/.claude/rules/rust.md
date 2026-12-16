---
paths:
  - "**/*.rs"
  - "**/Cargo.toml"
---

# Rust

- Look up crate APIs instead of guessing. For project dependencies, use the
  resolved version and source, not `latest`. Check `Cargo.lock` and follow the
  LSP's go-to-definition or the resolved package's `manifest_path` from
  `cargo metadata --format-version 1`. For Git and path dependencies, inspect
  that source directly. Use `--locked` for Cargo queries when a lockfile exists.
- For crates.io releases, follow https://docs.rs/llms.txt. Fetch rustdoc JSON
  at `https://docs.rs/crate/{name}/{version}/json.gz` for the exact version and
  filter with `gunzip -c | jq` instead of printing the whole file. If JSON is
  unavailable, inspect the source of that same release. Don't crawl docs.rs
  HTML pages.
- Check the build's enabled features with `cargo tree -e features -i {name}@{version}`
  using the relevant package, target, and feature flags. `cargo info` lists
  available registry features, not what's enabled; docs.rs may build with a
  different target or feature set.
- Add dependencies with `cargo add` instead of guessing versions, and verify
  compatibility with the project's `rust-version`.
