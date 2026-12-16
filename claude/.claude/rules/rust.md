---
paths:
  - "**/*.rs"
  - "**/Cargo.toml"
---

# Rust

- Look up crate APIs instead of guessing them, at the version in `Cargo.lock`.
  - Locked dependencies: read their source under `~/.cargo/registry/src/`
    (run `cargo fetch` first), or use the LSP's go-to-definition.
  - Other crates or versions: follow https://docs.rs/llms.txt. Fetch
    `https://docs.rs/crate/{name}/{version}/json.gz` and query it with
    `gunzip -c | jq`; never print the whole file. Releases built before
    2025-05-23 may return 404.
  - Versions and features: `cargo info {name}`. Don't crawl docs.rs HTML pages.
- Add dependencies with `cargo add`, which picks versions compatible with
  `rust-version`, instead of typing version numbers from memory.
