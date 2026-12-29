---
name: swift-rules
description: Use when planning, writing, editing, testing, reviewing, or releasing Swift, SwiftUI, SwiftData, or iOS/Xcode code, or before dispatching a Swift subagent.
---

# Swift and iOS Rules

## Domain Skills

Read only the skill matching the active task domain:

| Task scope | Skill |
| --- | --- |
| SwiftUI views, `@Observable`, `@Entry`, `ForEach`, localization, soft-deprecations | `~/.agents/skills/xcode-skills/swiftui-specialist/SKILL.md` |
| Resizable windows, safe areas, orientation, `UIScreen.main`, idiom, scene lifecycle | `~/.agents/skills/app-resizability/SKILL.md` |
| SDK 27 APIs or `@State` / `@ContentBuilder` compiler errors | `~/.agents/skills/xcode-skills/swiftui-whats-new-27/SKILL.md` |
| Async/await, actors, tasks, caches, `Sendable` | `~/.agents/skills/swift-concurrency-pro/SKILL.md` |
| SwiftData models, predicates, migrations, CloudKit | `~/.agents/skills/swiftdata-pro/SKILL.md` |
| Unit or integration tests (Swift Testing, XCTest) | `~/.agents/skills/xcode-skills/modernize-tests/SKILL.md` |
| Profiling, hangs, `.trace` / `.atrc` files | `~/.agents/skills/xcode-skills/xctrace/SKILL.md` |

## Swift, SwiftUI, and Testing Rules

- In SwiftUI, never mutate an ancestor or sibling `.sheet` binding to present another modal while a child `.sheet` is active because UIKit drops overlapping presentations. Store the requested follow-up action in local state, close the child sheet first, and run the follow-up callback inside `.sheet(..., onDismiss:)`.
- In Swift Testing helpers, accept `fileID: String = #fileID, filePath: String = #filePath, line: Int = #line, column: Int = #column` as direct default parameters and build `SourceLocation(fileID: fileID, filePath: filePath, line: line, column: column)` inside the helper body. Never nest `#line` inside a compound default argument expression (it evaluates at the helper declaration line). See `modernize-tests` for the public-API `#_sourceLocation` rule.
