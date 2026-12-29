#!/usr/bin/env python3
from __future__ import annotations

import json
import os
import sys
from pathlib import Path

RUST_EXTENSIONS = frozenset({".rs", ".c", ".h", ".cc", ".cpp", ".cxx", ".hh", ".hpp", ".hxx"})
RUST_FILENAMES = frozenset({"Cargo.toml"})
GO_EXTENSIONS = frozenset({".go"})
GO_FILENAMES = frozenset({"go.mod", "go.work"})
SWIFT_EXTENSIONS = frozenset({".swift", ".xcconfig", ".pbxproj"})

READ_TOOLS = frozenset({"read_file"})
SUBAGENT_TOOLS = frozenset({"invoke_subagent", "run_workflow"})
PATH_ARG_KEYS = ("Path", "path", "TargetFile", "target_file")

SWIFT_DOMAIN_PREFIXES = (
    ".agents/skills/swift-concurrency-pro/",
    ".agents/skills/swiftdata-pro/",
    ".agents/skills/app-resizability/",
    ".agents/skills/xcode-skills/modernize-tests/",
    ".agents/skills/xcode-skills/swiftui-specialist/",
    ".agents/skills/xcode-skills/swiftui-whats-new-27/",
    ".agents/skills/xcode-skills/xctrace/",
)

MODERN_GO_MARKERS = (
    "use-modern-go/scripts/run-tool",
    "go-modern-guidelines",
)


def emit(payload: dict[str, str]) -> int:
    sys.stdout.write(json.dumps(payload) + "\n")
    return 0


def normalize_path(raw: str) -> str:
    return raw.replace("\\", "/").strip()


def decode_arg_value(value: object) -> str:
    if isinstance(value, str):
        stripped = value.strip()
        if stripped and stripped[0] in ('"', "{", "["):
            try:
                decoded = json.loads(stripped)
            except json.JSONDecodeError:
                return value
            if isinstance(decoded, str):
                return decoded
            return json.dumps(decoded)
        return value
    if value is None:
        return ""
    return str(value)


def extract_target_path(payload: dict[str, object]) -> str:
    tool_call = payload.get("toolCall")
    if not isinstance(tool_call, dict):
        return ""
    args = tool_call.get("args")
    if not isinstance(args, dict):
        return ""
    for key in PATH_ARG_KEYS:
        if key in args:
            return normalize_path(decode_arg_value(args[key]))
    return ""


def is_ignored_path(target_path: str, artifact_dir: str) -> bool:
    if not target_path:
        return True
    if target_path.startswith("/tmp/") or target_path.startswith("/private/tmp/"):
        return True
    home_gemini = normalize_path(str(Path.home() / ".gemini")) + "/"
    if target_path.startswith(home_gemini):
        return True
    if artifact_dir:
        norm_artifact = normalize_path(artifact_dir).rstrip("/") + "/"
        if target_path.startswith(norm_artifact):
            return True
    return False


def detect_language(target_path: str) -> str | None:
    p = Path(target_path)
    name = p.name
    suffix = p.suffix.lower()
    if suffix in RUST_EXTENSIONS or name in RUST_FILENAMES:
        return "rust"
    if suffix in GO_EXTENSIONS or name in GO_FILENAMES:
        return "go"
    if suffix in SWIFT_EXTENSIONS:
        return "swift"
    return None


def is_compaction_entry(entry: dict[str, object]) -> bool:
    entry_type = str(entry.get("type", "")).lower()
    entry_source = str(entry.get("source", "")).lower()
    return "compact" in entry_type or "compact" in entry_source


def scan_transcript(transcript_path: str) -> tuple[set[str], bool, bool]:
    reads: set[str] = set()
    has_swift_skill = False
    has_modern_go_run = False

    with open(transcript_path, "r", encoding="utf-8") as fh:
        for line in fh:
            raw_line = line.strip()
            if not raw_line:
                continue
            try:
                entry = json.loads(raw_line)
            except json.JSONDecodeError:
                continue
            if not isinstance(entry, dict):
                continue
            if is_compaction_entry(entry):
                reads.clear()
                has_swift_skill = False
                has_modern_go_run = False
                continue

            tool_calls = entry.get("tool_calls")
            if not isinstance(tool_calls, list):
                continue
            for call in tool_calls:
                if not isinstance(call, dict):
                    continue
                name = str(call.get("name", ""))
                args = call.get("args")
                if not isinstance(args, dict):
                    continue
                if name in READ_TOOLS:
                    read_path = ""
                    for key in PATH_ARG_KEYS:
                        if key in args:
                            read_path = normalize_path(decode_arg_value(args[key]))
                            break
                    if not read_path:
                        continue
                    reads.add(read_path)
                    if any(prefix in read_path for prefix in SWIFT_DOMAIN_PREFIXES):
                        has_swift_skill = True
                elif name == "run_command":
                    cmd = decode_arg_value(args.get("CommandLine", ""))
                    if any(marker in cmd for marker in MODERN_GO_MARKERS):
                        has_modern_go_run = True
                elif name in SUBAGENT_TOOLS:
                    prompt = decode_arg_value(args.get("Prompt", ""))
                    script = decode_arg_value(args.get("Script", ""))
                    combined = prompt + "\n" + script
                    if any(marker in combined for marker in MODERN_GO_MARKERS):
                        has_modern_go_run = True

    return reads, has_swift_skill, has_modern_go_run


def has_read_suffix(reads: set[str], suffix: str) -> bool:
    return any(path == suffix or path.endswith("/" + suffix) for path in reads)


def find_missing(
    lang: str,
    reads: set[str],
    has_swift_skill: bool,
    has_modern_go_run: bool,
    require_swift_domain: bool,
) -> list[str]:
    missing: list[str] = []
    if lang == "rust":
        if not has_read_suffix(reads, "rust-c-rules/SKILL.md"):
            missing.append("~/.agents/skills/rust-c-rules/SKILL.md")
    elif lang == "go":
        if not has_read_suffix(reads, "go-rules/SKILL.md"):
            missing.append("~/.agents/skills/go-rules/SKILL.md")
        if not has_read_suffix(reads, "use-modern-go/SKILL.md"):
            missing.append("~/.agents/skills/use-modern-go/SKILL.md")
        if not has_modern_go_run:
            missing.append("sh ~/.agents/skills/use-modern-go/scripts/run-tool.sh list --file-path <file>")
    elif lang == "swift":
        if not has_read_suffix(reads, "swift-rules/SKILL.md"):
            missing.append("~/.agents/skills/swift-rules/SKILL.md")
        if require_swift_domain and not has_swift_skill:
            missing.append("at least one task-relevant Swift/Xcode skill under ~/.agents/skills/")
    return missing


def main() -> int:
    try:
        payload = json.loads(sys.stdin.read())
    except (json.JSONDecodeError, OSError):
        return emit({})
    if not isinstance(payload, dict):
        return emit({})

    target_path = extract_target_path(payload)
    artifact_dir = str(payload.get("artifactDirectoryPath", "") or "")
    if is_ignored_path(target_path, artifact_dir):
        return emit({})

    lang = detect_language(target_path)
    if lang is None:
        return emit({})

    transcript_path = str(payload.get("transcriptPath", "") or "").strip()
    if not transcript_path or not os.path.isfile(transcript_path):
        return emit({})

    try:
        reads, has_swift_skill, has_modern_go_run = scan_transcript(transcript_path)
    except OSError:
        return emit({})

    require_swift_domain = Path(target_path).suffix.lower() == ".swift"
    missing = find_missing(lang, reads, has_swift_skill, has_modern_go_run, require_swift_domain)
    if not missing:
        return emit({})

    reason = f"Load required {lang} skills before editing {target_path}: " + ", ".join(missing)
    return emit({"decision": "deny", "reason": reason})


if __name__ == "__main__":
    raise SystemExit(main())
