---
name: rapira-rules
description: Cross-repo engineering, docs, packaging, and verification rules for rapira, rapira-windows, and rapira-rs.github.io. Use when working in any Rapira repository.
---

# Rapira Cross-Repo Rules

- Only mention `php-src` when citing external sources or behaviors; do not mention competing projects such as FrankenPHP in documentation or communications.
- Use local `third-party/php-src` (or standard prefixes under `~/.local/share/`) for PHP source and builds; do not place PHP builds in scratch folders.
- Name configuration limit keys with the `<resource>_limit_<unit>` pattern (for example `memory_limit_mb` and `key_limit_bytes`), not `max_*`.
- Keep all issues and subtasks in the main `rapira-rs/rapira` repository even when they target external repositories.
- Whenever code, config, CLI flags, PHP APIs, or observable behavior change in `rapira`, check and update the English docs in `rapira-rs/rapira-rs.github.io`.
- In `rapira-rs.github.io`, frame library examples as general principles for the technology class rather than tying rules to one library.
- Keep Distroless images in `rapira-rs/rapira` so final assembly reuses existing Trixie PHP build stages.
- Maintain the Windows port in `rapira-windows` instead of mixing Windows and Unix code via `cfg` flags in the main repo.
- Do not use NTS PHP for new work. Exclude Intel macOS (arm64 only on macOS). Publish PGO profiles only for Linux (`x86-64` and `arm64`).
- Keep `rapira php` restricted to classic blocking PHP execution. Never expose server plugin classes, server Tokio runtimes, or Temporal bindings in `rapira php`; keep Temporal strictly in `rapira serve`.

## Verification: Linux, E2E, Miri, and Valgrind

- When syncing `rapira` to `maindev` with `rsync`, exclude `.cargo/config.toml` because it contains macOS `PHP_CONFIG` paths. Run Linux `cargo clippy --workspace --all-targets -- -D warnings` on `maindev` when changing Rust enum or struct layouts whose sizes can differ across targets.
- Before running `cargo test -p tests --test e2e --features e2e`, run `cargo build -p rapira_core --bin rapira` under the same `CARGO_TARGET_DIR` so e2e tests do not execute a stale or missing binary.
- For `rapira_bundle` under Miri, scope to pure-Rust modules such as `--lib vfs::` because archive tests call foreign C `ZSTD_createCCtx`.

Before pushing non-trivial Rust, FFI, concurrency, or C SAPI changes, keep `rust-toolchain.toml` on stable and run:

```fish
env CARGO_TARGET_DIR=target/miri PHP_CONFIG=$HOME/.local/share/php-zts/bin/php-config LD_LIBRARY_PATH=$HOME/.local/share/php-zts/lib RUSTFLAGS="--cfg tokio_unstable" cargo +nightly miri test -p <crate>
```

For `rapira_sapi`, pass `--no-fail-fast -- --skip failing_budget_reservation_does_not_block_fitting_request` (that stress test spins 100,000 unyielding iterations under Miri).

For Linux Valgrind, build `target/zts-debug/debug/rapira` with `PHP_CONFIG=$HOME/.local/share/php-zts-debug/bin/php-config`, keep temp fixtures in session scratch, and run:

```fish
env USE_ZEND_ALLOC=0 LD_LIBRARY_PATH=$HOME/.local/share/php-zts-debug/lib valgrind --leak-check=full --show-leak-kinds=definite,indirect --track-origins=yes target/zts-debug/debug/rapira <args>
```

Require 0 bytes definitely or indirectly lost and zero invalid reads, writes, frees, or `rapira`-origin uninitialized warnings.
