---
paths:
  - "**/*.rs"
  - "**/Cargo.toml"
---

# Rust

- Look up crate APIs instead of guessing them. Follow https://docs.rs/llms.txt: get signatures, items, and trait impls from rustdoc JSON at `https://docs.rs/crate/{name}/{version}/json.gz` (gzip; plain `/json` is zstd-compressed), and versions and features from the crates.io sparse index. Don't crawl docs.rs HTML pages.
