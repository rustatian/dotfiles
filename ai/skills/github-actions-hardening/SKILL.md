---
name: github-actions-hardening
description: Audit and harden GitHub Actions workflows (.github/workflows/*.yml) for script injection, privileged triggers, SHA-pinning, least-privilege GITHUB_TOKEN scopes, OIDC, secret handling, and self-hosted runners.
---

# GitHub Actions Hardening Reference

## Trigger Trust Matrix

| Trigger | Context | Token / Secrets | Risk |
| --- | --- | --- | --- |
| `push`, same-repo `pull_request` | Contributor repo | Configured scope | Normal |
| Fork `pull_request` | Fork head | Read-only, no secrets | Safe by design |
| `pull_request_target`, `workflow_run`, `issue_comment`, `issues` | Base repo | Read/write + secrets | High (untrusted trigger) |

- Never check out and run fork/PR code (`ref: ${{ github.event.pull_request.head.sha }}`) inside `pull_request_target` or `workflow_run` (RCE with privileged token).
- Safe split: run untrusted build/test in `pull_request` and upload results with `actions/upload-artifact`; process only artifacts in a separate `workflow_run` (`types: [completed]`) workflow.

## Script Injection (`${{ }}`)

- The runner expands `${{ expr }}` into the shell script text before execution. Pass attacker-controlled values through `env:` and double-quote `"$VAR"` (or read `process.env.*` in `actions/github-script`).
- High-risk contexts: `github.event.issue.{title,body}`, `github.event.pull_request.{title,body,head.ref,head.label}`, `github.head_ref`, `github.event.comment.body`, `github.event.review.body`, `github.event.review_comment.body`, `github.event.commits.*.message`, `github.event.head_commit.message`, `github.event.commits.*.author.{email,name}`, `github.event.pages.*.page_name`.
- For multiline writes to `$GITHUB_ENV` or `$GITHUB_OUTPUT`, use a random delimiter instead of raw untrusted text.
- Validate untrusted custom action inputs (for example branch names) before passing them to shells or tools.

```yaml
- env:
    ISSUE_TITLE: ${{ github.event.issue.title }}
  run: printf '%s\n' "$ISSUE_TITLE"
```

## Permissions, OIDC, and Secrets

- Set top-level `permissions: {}` (or `contents: read`) and grant only needed per-job scopes (`contents`, `pull-requests`, `issues`, `actions`, `packages`, `id-token`, `deployments`, `checks`, `statuses`).
- Flag missing `permissions:` (inherits repo default), `permissions: write-all`, and unused `write` scopes.
- Prefer OIDC (`id-token: write`) with cloud role assumption (for example `aws-actions/configure-aws-credentials` with `role-to-assume`, `google-github-actions/auth`, or `azure/login`) over static cloud keys.
- Never print secrets or enable `set -x` / `bash -x` in steps that touch secrets. Never pass secrets to untrusted code or unverified third-party actions.

## Supply Chain and Runners

- Pin third-party actions (anything outside `actions/*` and `github/*`) to a full 40-character commit SHA with a version comment: `uses: owner/repo@<40-char-sha> # vX.Y.Z`. Flag `@main`, `@master`, or any branch ref as high risk. SHA-pinning first-party `actions/*` is recommended.
- Configure `.github/dependabot.yml` with `package-ecosystem: github-actions` to update pinned SHAs.
- Treat artifacts downloaded in `workflow_run` as untrusted (guard against path traversal `../` and cache poisoning across trust boundaries).
- Set `persist-credentials: false` on `actions/checkout` whenever later steps execute untrusted code.
- Never attach self-hosted runners to public repositories that run fork PRs.
