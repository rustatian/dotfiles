# Language Skill Loading

- Before writing, editing, testing, or reviewing Rust, C, or C++ files (`.rs`, `Cargo.toml`, `.c`, `.h`, `.cc`, `.cpp`, `.cxx`, `.hh`, `.hpp`, `.hxx`), read `~/.agents/skills/rust-c-rules/SKILL.md` first. Read domain skills only when the task matches them.
- Before writing, editing, testing, or reviewing Go files (`.go`, `go.mod`, `go.work`), read `~/.agents/skills/go-rules/SKILL.md` and `~/.agents/skills/use-modern-go/SKILL.md`, and run `sh ~/.agents/skills/use-modern-go/scripts/run-tool.sh list --file-path <file>`. Read domain skills only when the task matches them.
- Before writing, editing, testing, or reviewing Swift or Xcode files (`.swift`, `.xcconfig`, `.pbxproj`), read `~/.agents/skills/swift-rules/SKILL.md` first. For `.swift` files, also read only the specific Swift/Xcode skill matching the task domain (do not preload unrelated Swift skills on small edits).
- Do not skip skill reads for small fixes, review revisions, or after context compaction.
- Include the exact required `SKILL.md` paths (and matching reference paths when needed) in every `invoke_subagent`, `run_workflow`, or `swarm` brief for Rust, C/C++, Go, or Swift work.
