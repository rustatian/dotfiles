---
name: python-rules
description: Python warning hygiene, instance state, and typed error response rules. Use when writing or reviewing Python code.
---

# Python Rules

- Do not disable warnings without a concrete technical reason.
- Run Python test suites with `-W error` so `ResourceWarning` and deprecation warnings fail immediately.
- Wrap `sqlite3.connect(...)` in `contextlib.closing(...)` when using a `with` block because `sqlite3.Connection.__exit__` commits or rolls back transactions without closing the connection.
- Store per-instance state on `self` and keep loggers module-global.
- Return typed error responses instead of `IsOk`-style boolean flags.
