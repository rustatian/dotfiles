---
name: rapira-release
description: Prepares, validates, and merges a Rapira release across rapira-rs/rapira and rapira-rs/rapira-rs.github.io. Use when preparing, auditing, or publishing a Rapira release, curating release-please notes, updating the website roadmap and releases page, or merging release PRs.
---

# Rapira Release Runbook

Follow `docs-and-pr-rules` for shared PR, `release-please` delimiter/freeze/recovery, bot-thread, and cancelled macOS CI rules. Follow `rapira-rules` for cross-repo constraints.

## 1. Audit Release Scope

1. Inspect the open `release-please` PR on `rapira-rs/rapira` (branch `release-please--branches--main--components--rapira_core`).
2. List commits since the previous tag with `git log vPREV..origin/main` and map commits to PRs and issues via `gh api repos/rapira-rs/rapira/commits/<sha>/pulls`.
3. Inspect open PRs on `rapira-rs/rapira-rs.github.io`, `rapira-rs/sdk-php`, and `rapira-rs/contract`.
4. If a runtime requirement, configuration pin, or warning exists only in a blog post or SDK README, add it to the canonical English docs in `rapira-rs/rapira-rs.github.io`.
5. Fix valid automated review findings on open website PRs and resolve bot threads without replying.

## 2. Curate `CHANGELOG.md` and `release-please` PR Body

1. Verify each changelog claim against source code. Exclude internal CI, test, fuzz, lockfile, and dependency-only commits unless users observe a behavior change.
2. Group entries under headings matching existing Rapira releases: `### ⚠️ Breaking Changes`, `### 🎯 Core`, `### 📊 Observability`, and per-plugin headings such as ``### 📦 `http` plugin``, ``### 📦 `grpc` plugin``, and ``### 📦 `static_files` middleware``.
3. Format each bullet on one line: `- <emoji> **Title Case Name**: One or two short sentences, <refs>.` with `✨` (new), `🐛` (fix), `🧹` (change or breaking), and `⚡` (performance). Reference issues as `BUG [#N](...) (thanks @reporter)`, `FR [#N](...)`, or PRs as `[#N](...)`.
4. After explicit user approval, edit `CHANGELOG.md` on `release-please--branches--main--components--rapira_core` in a disposable `/tmp` worktree, commit with `git commit -s -S -m "docs: summarize X.Y.Z release notes"`, push without `--force`, and mirror the curated section into the PR body with `gh pr edit --body-file`.

## 3. Prepare `docs/vX.Y` on `rapira-rs/rapira-rs.github.io`

`rapira-rs.github.io` is English-only (`static/{ru,es,zh,pl}/` are static redirects):

1. Update `data/roadmap/{meta,en}.toml`: move shipped items to `shipped`, promote the next milestone to `active`, and align with `rapira-rs/rapira` milestones and open issues.
2. Add `## vX.Y.0 {#vX-Y-0}` to `content/docs/releases.md` summarizing user-visible changes and linking updated docs.
3. Audit docs against `vPREV..origin/main` for feature drift and update hardcoded previous-version download URLs in `content/docs/installation.md`.
4. Commit with `git commit -s -S` on `docs/vX.Y`. Do not push or open the PR before user confirmation.

## 4. Validate Combined Website Locally

1. Create a disposable `/tmp` worktree of `rapira-rs/rapira-rs.github.io` at `origin/main` and run `git merge --no-edit` for each open feature PR branch and `docs/vX.Y` to confirm zero conflicts.
2. Pass `--no-ext-diff` to `git diff` inside scripted checks. Confirm zero em-dashes, en-dashes, or hard-wrapped prose in changed files.
3. Run:
   ```fish
   hugo --gc --minify --cleanDestinationDir
   pagefind_extended --site public
   lychee --offline --root-dir "$PWD/public" public
   lychee --offline --include-fragments --index-files index.html --root-dir "$PWD/public" public
   node --test tests/app.test.mjs tests/site.test.mjs
   ```
4. Remove the temporary worktree after validation passes.

## 5. Confirm and Merge

After explicit user approval:

1. Merge open feature and blog PRs on `rapira-rs/rapira-rs.github.io` first so new pages and anchors exist on `main`.
2. Rebase `docs/vX.Y` onto `origin/main`, push, open the PR, wait for `CI/Build`, merge, and confirm `Deploy to GitHub Pages` succeeds.
3. Verify the `release-please` PR on `rapira-rs/rapira` still has the curated `CHANGELOG.md`, intact `---` delimiters, and `autorelease: pending`. Apply the `docs-and-pr-rules` cancelled-macOS-CI check if needed, then merge.

## 6. Post-Merge Verification and Cleanup

1. Watch the `Release` workflow on `rapira-rs/rapira` and verify tag `vX.Y.0` and the draft GitHub release with curated notes.
2. Sync local `rapira/core` and `rapira-rs.github.io` to `origin/main`, fetch tags (`git fetch --tags --prune`), delete merged local branches, and remove `/tmp` worktrees.
3. Save a release summary document to `krakozhia` (`project: "rapira"`).
