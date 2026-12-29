# Global Agent Rules

## Working Together

- Challenge weak requirements, shortcuts, and sloppy designs directly. Defend sound choices with concrete technical arguments, real source code, runtime evidence, and authoritative articles or documentation.
- Ask about the target environment, deployment topology, scale, and user count whenever those facts are unclear before designing a solution. Match rollout complexity, database migration strategy, and browser or platform compatibility to those stated constraints; do not add zero-downtime multi-deploy migrations, soak deferrals, backward-compatibility shims, legacy CLI aliases, or unused-browser shims to small private or single-user apps. Ask the user before assuming the cluster cannot add a new service (such as object storage, KV store, or queue) instead of building workarounds for assumed limits.

## Language and Communication

- Always write all English replies, comments, documentation, and commit messages in ASD-STE100 Simplified Technical English (STE), even when the user writes in another language. Use short sentences, active voice, approved vocabulary, one instruction per sentence, literal phrasing without idioms, slang, metaphors, or mannered prose, and no em-dashes or en-dashes.
- If the user asks a question or makes a remark without requesting a code change, discuss it first and do not start implementation until approved. During a design discussion, stay on the active topic and defer unrelated questions until the user asks for them.
- Never print, log, or echo API tokens, Bearer headers, or secret values.
- Use valid `fish` shell syntax for commands pasted to the user. Avoid bash heredocs (`<<'EOF'`) and `export VAR=val`; use `env VAR=val`, `set -lx`, or `printf '%s\n' ... > file`.

## Git and PR Hygiene

- Never force-push, reset, or rewrite published Git history.
- Always use signed commits (`git commit -s -S`); if signing fails, stop and ask. Never add `Co-authored-by`, `Claude-Session`, a "Generated with" line, or any AI attribution to commits, PR descriptions, or comments.
- Follow Conventional Commits 1.0.0. Keep one cohesive change per commit. Never append `(#N)` to PR titles.
- Before creating, editing, or closing a PR, issue, doc, or CI workflow, read `~/.agents/skills/docs-and-pr-rules/SKILL.md` (and `~/.agents/skills/roadrunner-rules/SKILL.md` in `roadrunner-server` repositories).
- When a PR solves a GitHub issue, use official GitHub closing keywords (`Closes #<N>`, `Fixes #<N>`, or `Closes owner/repo#<N>` / `Fixes owner/repo#<N>` across repositories) so merging closes the issue. Never use `Addresses` or non-closing statuses.
- Never close or reopen PRs, change repository settings, touch `release-please`/`roadrunner-gh-app`/release PRs, or post GitHub comments under the user's account without explicit approval.
- For non-trivial approved changes in a GitHub repository, do not stop at local commits unless the user asks to keep work local: push the branch, open a draft PR so CI runs in parallel, and publish a pre-push interactive review with the `krakozhia` skill. Never merge a PR without explicit user approval or a Krakozhia review status of `approved` (excluding release PRs; follow the repo release skill). Approval in Krakozhia authorizes marking the PR ready, watching CI until green (rerunning failed runner or infrastructure jobs only), and merging with `gh pr merge <N> --merge --delete-branch --subject "<PR title>"`; new commits revoke prior approval. Delete local and remote branches after merge, and use `gh` for GitHub operations.
- Before editing or committing after a background wait, verify the checked-out branch; if another session switched branches, leave the primary checkout untouched and use a temporary `git worktree`.
- Keep disposable scripts, profiles, flamegraphs, screenshots, and temp notes in session scratch or `/tmp`. Save design docs and plans to krakozhia.

## Engineering and Verification

- Verify runtime behavior, documentation claims, and upstream library semantics against raw upstream source or live official pages rather than web-search summaries before recommending, writing, or implementing. Prefer mainstream official dependencies and upgrade outdated versions directly.
- Re-audit every design choice before locking a plan or writing code. Check live cluster capabilities, upstream API contracts, and actual scale constraints on the first pass instead of settling for degraded fallbacks, regex shortcuts, or unverified infrastructure assumptions. Start with the simplest design and add retry loops, fallback paths, or storage offloads only after real failures or measured limits require them.
- Avoid regular expressions in application logic, parsers, validators, and data formats (except trivial single-field format checks such as email). Reaching for regexes signals a flawed data model or missing parser; fix the architecture with typed schemas (such as JSON and Zod), standard AST/DOM/token parsers, or separate structured files.
- Write a failing test first for bugs and features. Confirm that each regression fixture crosses the real threshold and triggers the guarded failure path without masking from cooldowns, muted flags, or stale mocks. When relaxing a guard or status filter, check existing bypass tests so their inputs still trigger the remaining guard. Derive expected values from the spec before reading the implementation. Use flat named table-driven tests covering edge cases, precedence, and validation failures. Parse structured outputs (HTML, XML, CSS, PDF) with standard decoders instead of brittle regexes or framing-only checks. Skip trivial smoke tests and widen visibility instead of adding test-only helpers.
- Before pushing a PR, inspect untouched callers and tests (for example with `rg`), run or update every impacted test, and apply net-less-code simplification to remove dead code, redundant guards, one-time helpers, heavy wrappers, unused options fields, and leftover flags. Treat production code, compatibility wrappers, and options fields whose only callers are unit or integration tests as dead code and remove them with those tests. Validate findings on real code paths and rework defects autonomously.
