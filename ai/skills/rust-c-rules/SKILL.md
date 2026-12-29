---
name: rust-c-rules
description: Use when planning, writing, editing, testing, reviewing, or optimizing Rust, C, or FFI code, or before dispatching a Rust subagent.
---

# Rust and C Rules

## Domain Skills

- Temporal workflows, activities, or workers in Rust: `~/.agents/skills/temporal-developer/SKILL.md` (`references/rust/rust.md` and matching `references/core/*.md`).
- SQL queries, migrations, or PostgreSQL stores: `~/.agents/skills/postgres-best-practices/SKILL.md`.

## Unsafe, FFI, and Engineering Rules

- Split oversized modules and long orchestration functions into cohesive modules and typed structs or enums. Replace multi-branch `if`/`else if` chains dispatching on one expression, literal, enum, range, or discriminant pair with `match`; use `eq_ignore_ascii_case` match guards instead of hot-path `.to_ascii_lowercase()`.
- Use `async fn` on concrete `impl` blocks. On `pub trait` methods that require `Send` futures, use `-> impl Future<Output = ...> + Send` until stable Return Type Notation removes the `async_fn_in_trait` lint.
- Verify `unsafe impl Send`/`Sync` invariants and guard soundness-critical invariants with runtime `assert!`, not `debug_assert!`.
- For Rust edition 2024 FFI bindings, use `bindgen >= 0.71` (emits `unsafe extern`) and `cbindgen >= 0.28` (supports `#[unsafe(no_mangle)]`).
- Use private named structs for multi-field results, stored state, and related parameters instead of opaque tuples such as `(usize, usize)`. Use tuples only when an external API requires them or the types are distinct and immediately clear.
- Prefer calling `libc` directly over adding wrapper crates around OS or POSIX interfaces.
- In FFI, pass `Arc::into_raw`/`Arc::from_raw` or inner handles directly instead of single-field wrappers around `Arc` or `Clone` handles.
- Inspect upstream crate struct fields and sibling constructors before adding custom statics so you do not duplicate a resource the dependency already owns.
- When profiling Rust binaries, build with debug info and frame pointers (`-C force-frame-pointers=yes`) without clobbering `.cargo/config.toml` `RUSTFLAGS` (preserve repo flags such as `--cfg tokio_unstable` or `-fuse-ld=mold`). Disable ASLR on Linux (`setarch $(uname -m) -R`) when comparing runs, and inspect binary or monomorphization size with `cargo-bloat` and `cargo-llvm-lines`.
- Run `clang-format` and `clang-tidy` when C or C++ code changes. Keep tests Miri-safe by testing thresholds instead of large copy loops.
