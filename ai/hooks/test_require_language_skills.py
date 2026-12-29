from __future__ import annotations

import json
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

HOOK_PATH = Path(__file__).resolve().parent / "require-language-skills.py"


def make_read_entry(path: str, step_index: int = 1) -> dict[str, object]:
    return {
        "step_index": step_index,
        "source": "MODEL",
        "type": "PLANNER_RESPONSE",
        "status": "DONE",
        "tool_calls": [
            {
                "name": "read_file",
                "args": {
                    "Path": json.dumps(path),
                },
            }
        ],
    }


def make_run_entry(command_line: str, step_index: int = 2) -> dict[str, object]:
    return {
        "step_index": step_index,
        "source": "MODEL",
        "type": "PLANNER_RESPONSE",
        "status": "DONE",
        "tool_calls": [
            {
                "name": "run_command",
                "args": {
                    "CommandLine": json.dumps(command_line),
                },
            }
        ],
    }


def make_subagent_entry(prompt: str, step_index: int = 3) -> dict[str, object]:
    return {
        "step_index": step_index,
        "source": "MODEL",
        "type": "PLANNER_RESPONSE",
        "status": "DONE",
        "tool_calls": [
            {
                "name": "invoke_subagent",
                "args": {
                    "Prompt": json.dumps(prompt),
                },
            }
        ],
    }


def make_compact_entry(step_index: int = 10) -> dict[str, object]:
    return {
        "step_index": step_index,
        "source": "SYSTEM",
        "type": "CONTEXT_COMPACTION",
        "status": "DONE",
    }


class RequireLanguageSkillsHookTest(unittest.TestCase):
    def _run_hook(self, payload_text: str) -> dict[str, object]:
        result = subprocess.run(
            [sys.executable, str(HOOK_PATH)],
            input=payload_text,
            text=True,
            capture_output=True,
            check=False,
        )
        self.assertEqual(result.returncode, 0, f"stderr={result.stderr!r}")
        data = json.loads(result.stdout)
        self.assertIsInstance(data, dict)
        return data

    def test_cases(self) -> None:
        home = Path.home()
        rust_rules = str(home / ".agents/skills/rust-c-rules/SKILL.md")
        go_rules = str(home / ".agents/skills/go-rules/SKILL.md")
        modern_go = str(home / ".agents/skills/use-modern-go/SKILL.md")
        swift_rules = str(home / ".agents/skills/swift-rules/SKILL.md")
        swiftdata_pro = str(home / ".agents/skills/swiftdata-pro/SKILL.md")
        swiftui_spec = str(home / ".agents/skills/xcode-skills/swiftui-specialist/SKILL.md")
        app_resizability = str(home / ".agents/skills/app-resizability/SKILL.md")
        excluded_xcode = str(home / ".agents/skills/xcode-skills/app-intents-specialist/SKILL.md")
        modern_go_cmd = f"sh {home / '.agents/skills/use-modern-go/scripts/run-tool.sh'} list --file-path foo.go"

        with tempfile.TemporaryDirectory() as tmp:
            tmp_dir = Path(tmp)
            artifact_dir = tmp_dir / "artifacts"
            artifact_dir.mkdir()

            cases: list[tuple[str, str, list[dict[str, object]] | None, str, list[str]]] = [
                ("non_code_md_allows", "/repo/README.md", [], "allow", []),
                ("non_code_json_allows", "/repo/config.json", [], "allow", []),
                ("non_code_yaml_allows", "/repo/ci.yaml", [], "allow", []),
                ("non_code_sh_allows", "/repo/sync.sh", [], "allow", []),
                ("non_code_py_allows", "/repo/script.py", [], "allow", []),
                ("tmp_rust_allows", "/tmp/foo.rs", [], "allow", []),
                ("private_tmp_go_allows", "/private/tmp/foo.go", [], "allow", []),
                ("artifact_go_allows", str(artifact_dir / "scratch" / "x.go"), [], "allow", []),
                ("gemini_path_allows", str(home / ".gemini/config/hooks/x.rs"), [], "allow", []),
                (
                    "rust_without_reads_denies",
                    "/repo/src/lib.rs",
                    [],
                    "deny",
                    ["rust-c-rules/SKILL.md"],
                ),
                (
                    "rust_with_rules_read_allows",
                    "/repo/src/lib.rs",
                    [make_read_entry(rust_rules)],
                    "allow",
                    [],
                ),
                (
                    "cpp_without_reads_denies",
                    "/repo/src/native.cpp",
                    [],
                    "deny",
                    ["rust-c-rules/SKILL.md"],
                ),
                (
                    "hpp_with_rules_read_allows",
                    "/repo/include/api.hpp",
                    [make_read_entry(rust_rules)],
                    "allow",
                    [],
                ),
                (
                    "go_without_reads_denies",
                    "/repo/main.go",
                    [],
                    "deny",
                    ["go-rules/SKILL.md", "use-modern-go/SKILL.md", "run-tool.sh list"],
                ),
                (
                    "go_with_reads_and_run_command_allows",
                    "/repo/main.go",
                    [
                        make_read_entry(go_rules),
                        make_read_entry(modern_go),
                        make_run_entry(modern_go_cmd),
                    ],
                    "allow",
                    [],
                ),
                (
                    "go_with_reads_and_subagent_allows",
                    "/repo/main.go",
                    [
                        make_read_entry(go_rules),
                        make_read_entry(modern_go),
                        make_subagent_entry(f"Run {modern_go_cmd} before editing."),
                    ],
                    "allow",
                    [],
                ),
                (
                    "go_missing_tool_run_denies",
                    "/repo/main.go",
                    [make_read_entry(go_rules), make_read_entry(modern_go)],
                    "deny",
                    ["run-tool.sh list"],
                ),
                (
                    "go_work_without_reads_denies",
                    "/repo/go.work",
                    [],
                    "deny",
                    ["go-rules/SKILL.md", "use-modern-go/SKILL.md", "run-tool.sh list"],
                ),
                (
                    "go_work_with_reads_and_run_command_allows",
                    "/repo/go.work",
                    [
                        make_read_entry(go_rules),
                        make_read_entry(modern_go),
                        make_run_entry(modern_go_cmd),
                    ],
                    "allow",
                    [],
                ),
                (
                    "swift_without_reads_denies",
                    "/repo/App/View.swift",
                    [],
                    "deny",
                    ["swift-rules/SKILL.md"],
                ),
                (
                    "xcconfig_without_reads_denies",
                    "/repo/Config/Debug.xcconfig",
                    [],
                    "deny",
                    ["swift-rules/SKILL.md"],
                ),
                (
                    "pbxproj_without_reads_denies",
                    "/repo/App.xcodeproj/project.pbxproj",
                    [],
                    "deny",
                    ["swift-rules/SKILL.md"],
                ),
                (
                    "swift_with_swiftdata_pro_allows",
                    "/repo/App/View.swift",
                    [make_read_entry(swift_rules), make_read_entry(swiftdata_pro)],
                    "allow",
                    [],
                ),
                (
                    "swift_with_xcode_skill_allows",
                    "/repo/App/View.swift",
                    [make_read_entry(swift_rules), make_read_entry(swiftui_spec)],
                    "allow",
                    [],
                ),
                (
                    "swift_with_app_resizability_allows",
                    "/repo/App/ViewController.swift",
                    [make_read_entry(swift_rules), make_read_entry(app_resizability)],
                    "allow",
                    [],
                ),
                (
                    "swift_with_excluded_xcode_skill_denies",
                    "/repo/App/View.swift",
                    [make_read_entry(swift_rules), make_read_entry(excluded_xcode)],
                    "deny",
                    ["Swift/Xcode skill"],
                ),
                (
                    "xcconfig_with_only_swift_rules_allows",
                    "/repo/Config/Debug.xcconfig",
                    [make_read_entry(swift_rules)],
                    "allow",
                    [],
                ),
                (
                    "pbxproj_with_only_swift_rules_allows",
                    "/repo/App.xcodeproj/project.pbxproj",
                    [make_read_entry(swift_rules)],
                    "allow",
                    [],
                ),
                (
                    "swift_only_rules_denies",
                    "/repo/App/View.swift",
                    [make_read_entry(swift_rules)],
                    "deny",
                    ["Swift/Xcode skill"],
                ),
                (
                    "compaction_resets_rust_reads",
                    "/repo/src/lib.rs",
                    [
                        make_read_entry(rust_rules, 1),
                        make_compact_entry(2),
                    ],
                    "deny",
                    ["rust-c-rules/SKILL.md"],
                ),
                (
                    "reread_after_compaction_allows",
                    "/repo/src/lib.rs",
                    [
                        make_read_entry(rust_rules, 1),
                        make_compact_entry(2),
                        make_read_entry(rust_rules, 3),
                    ],
                    "allow",
                    [],
                ),
                (
                    "missing_transcript_fails_open",
                    "/repo/src/lib.rs",
                    None,
                    "allow",
                    [],
                ),
            ]

            for name, target_path, entries, want_mode, want_substrings in cases:
                with self.subTest(name=name):
                    transcript_path = tmp_dir / f"{name}.jsonl"
                    if entries is not None:
                        lines = [json.dumps(entry) for entry in entries]
                        transcript_path.write_text("\n".join(lines) + ("\n" if lines else ""), encoding="utf-8")
                    payload = {
                        "toolCall": {
                            "name": "edit_file",
                            "args": {"Path": target_path},
                        },
                        "transcriptPath": str(transcript_path),
                        "artifactDirectoryPath": str(artifact_dir),
                    }
                    got = self._run_hook(json.dumps(payload))
                    if want_mode == "allow":
                        self.assertEqual(got, {})
                    else:
                        self.assertEqual(set(got.keys()), {"decision", "reason"})
                        self.assertEqual(got["decision"], "deny")
                        reason = str(got["reason"])
                        for expected in want_substrings:
                            self.assertIn(expected, reason)

    def test_malformed_stdin_fails_open(self) -> None:
        self.assertEqual(self._run_hook("{not valid json"), {})


if __name__ == "__main__":
    unittest.main()
