---
name: open-pr
description: >
  Open a pull request when coding work is finished, without being asked. Use at the end of any
  task that changed files in a git repo with a remote (fix, feature, refactor, docs, config), and
  when the user says "open a PR", "ship it", "put it up", or "make a PR". Branches, commits,
  pushes and opens the PR; never merges.
---

# Open a PR when the work is done

Finished code work ends with an open PR and its link in the reply. The user should not have to ask.

## When to skip

- Nothing changed, or the task was read-only (question, investigation, review, plan).
- The user said not to commit, push or open a PR, or asked for local-only changes.
- No git remote, or the repo's instructions say changes go somewhere other than a PR.
- A PR for this branch already exists: push the new commits to it and give its link instead.

## Steps

1. **Check.** Run the repo's documented checks for the change (lint, typecheck, tests, or a
   pre-push command such as `pnpm check`). Fix what your change broke before opening the PR. If a
   failure isn't from your change, say exactly what fails in the PR.
2. **Branch.** If you are on the default branch, create a descriptive branch first. Never push to
   the default branch.
3. **Commit.** Stage only the files this task changed. Never stage secrets (`.env*`,
   credentials, local settings). Write a short imperative subject and add any attribution lines
   the harness or repo asks for. Use the repo's hooks; don't skip them with `--no-verify`.
4. **Push.** `git push -u origin <branch>`.
5. **Open the PR** ready for review, never as a draft, against the default branch (or the base the user named). Prefer the host's
   PR tool when one exists; otherwise `gh pr create`. If the repo has a PR template
   (`.github/pull_request_template.md` or similar), fill in every heading. Otherwise write what
   changed, why, and how it was checked. If something can only be tested after merge, give the
   steps to test it in staging or production. Add any PR attribution the harness asks for.
6. **Link and report.** Link the PR if the host has a linking tool. End the reply with the PR URL
   and the state of checks.

## Don't

- Merge, enable auto-merge, or release unless the user asked.
- Bundle unrelated work into the PR. If the worktree has changes you didn't make, leave them out.
- Open a PR for half-done work just to have one. Finish first. If you're blocked, say what's
  left in your reply instead.
- Open a draft, unless the user asks for one or the repo names your workflow as an exception.
