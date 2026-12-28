# Upstream RSCode Rust Source (`v1.151.0.6`)

This directory contains the **genuine, unmodified upstream Rust workspace** (`native/`) from **[rokartur/rscode](https://github.com/rokartur/rscode)** ([rscode.app](https://rscode.app/)) matching the exact distributed application version:

- **Upstream Repository:** `https://github.com/rokartur/rscode`
- **Tag:** `v1.151.0.6`
- **Commit SHA:** `408c9e284dbfa3ce12127391db5fb3cbb55e3b5d`
- **Rust Toolchain:** `1.100.0` (pinned in `rust-toolchain.toml`, Rust 2024 edition)

## Licensing & Attribution

- **RSCode:** Copyright (c) 2026 - present Artur Rok — licensed under the **Apache License, Version 2.0** ([LICENSE.txt](LICENSE.txt)).
- **Derived Notices:** Visual Studio Code & third-party notices ([NOTICE.txt](NOTICE.txt)).
- **Vendored Crates (`vendor/`):** Preserved verbatim from upstream (`gpui-fast`, `khronos-egl`, `notify`, `onig`; see [vendor/README.md](vendor/README.md)) so `Cargo.toml` `[patch]` dependencies remain intact. Symlink stubs inside `vendor/gpui-fast/` were materialized as regular copies of their target `LICENSE` / `README.md` files for Windows compatibility.
