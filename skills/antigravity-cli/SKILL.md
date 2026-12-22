---
name: antigravity-cli
description: Run Google's Antigravity CLI (`agy`) from another agent, for a task or second-opinion review on Gemini. Use before calling `agy`.
---

# Antigravity CLI

Run `agy --help` and `agy models` first, because flags and model slugs change between versions.

- **One-shot run:** `agy -p "<prompt>" --model gemini-4-neon-high` runs once and prints the answer. Add `--print-timeout 15m` so it cannot hang. An unknown model slug exits non-zero; it does not fall back.
- **Output for scripts:** `--output-format json` (or `stream-json`), and `--json-schema <file|schema>` for structured output.
- **Effort:** pick it in the slug (`gemini-4-neon-low|medium|high|xhigh`) or with `--effort`. Use `high` by default and `xhigh` for hard problems.
- **Permissions:** `agy -p` runs in `auto` mode, so workspace edits and sandboxed commands run without asking. Anything that needs approval is silently denied: the run still exits 0 and prints a notice on stderr, so read stderr before trusting the result.
  - For a read-only review, use `--mode plan`.
  - Allow specific commands under `permissions.allow` in `~/.gemini/antigravity-cli/settings.json`, for example `"command(regex:pnpm (lint|test))"`.
  - Use `--dangerously-skip-permissions` only inside a disposable sandbox.
- **Follow-ups:** `agy -p "<prompt>" -c` continues the last conversation; `--conversation <id>` resumes a specific one.
- **Sign-in:** it uses the cached sign-in from an interactive `agy` session on this machine. If it isn't signed in, ask the user to run `agy` once. Never paste keys into prompts.

Docs: https://antigravity.google/docs/cli/headless
