# fleet

My shared agent setup: one set of skills and subagents, installed the same way on every machine I use. I keep the list short on purpose: only skills I actually use.

## Skills

| Skill | From | What it's for |
| --- | --- | --- |
| `design-principles` | Fleet | Turns recurring tradeoffs into decision rules with examples and exceptions. |
| `project-goals` | Fleet | Defines project and subsystem measures, baselines, targets and guardrails. |
| `empirical-research` | Fleet | Tests an idea against project goals, principles and relevant skills with a reproducible comparison. |
| `frontend-design` | [anthropics/skills](https://github.com/anthropics/skills/tree/main/skills/frontend-design) | Gives new or existing interfaces a distinct visual direction through typography, color, and layout. |
| `impeccable` | [pbakaus/impeccable](https://github.com/pbakaus/impeccable) | Frontend design, critique, and polish. Ships with four subagents in `agents/`. |
| `find-animation-opportunities` | [emilkowalski/skills](https://github.com/emilkowalski/skills) | Finds UI that should animate and proposes exact motion values. Read-only. |
| `animate` | emilkowalski/skills | Builds an animation from scratch: whether to animate, then tool, properties, curve, duration, interruption, and exit. Writes the code. |
| `review-animations` | emilkowalski/skills | Reviews motion code against a strict craft bar. `animate` writes code to pass it. |
| `emil-design-eng` | emilkowalski/skills | Emil Kowalski's design-engineering guide: interaction polish, component details, and when and how to animate. |
| `break-ui` | emilkowalski/skills | Stress-tests a component with realistic worst-case data behind a dev-only "Demo data / Worst case" toggle, then reports each break with its fix. |
| `ponytail` | [DietrichGebert/ponytail](https://github.com/DietrichGebert/ponytail) | Lazy senior dev mode: the smallest change that fully solves the task. Levels `lite`, `full` (default), `ultra`; say "stop ponytail" to turn it off. |
| `ponytail-review` | DietrichGebert/ponytail | Reviews a change for logic, safety, load, tests, speed and bloat. |
| `ponytail-audit` | DietrichGebert/ponytail | One-shot whole-repo audit, ranked. Changes nothing. |
| `maintain-verification-skill` | [pstack](https://github.com/cursor/plugins/tree/main/pstack) | Keeps a project's verification skill accurate over time. |
| `create-formal-verification-skill` | pstack | Verifies tricky concurrency/state-machine properties formally and generates a project-local skill to recheck them. |
| `statechart` | pstack | Checks a TLA+ model or Lean 4 proof, renders it as Mermaid, and shows the shortest path to any rule break. |
| `why` | pstack | Explains why something was built a certain way from git history, commits, and PR discussions rather than guessing from code. |
| `principle-*` (24 skills) | pstack | Standalone engineering principles (`laziness-protocol`, `foundational-thinking`, `redesign-from-first-principles`, `attack-the-premise`, `subtract-before-you-add`, `minimize-reader-load`, `outcome-oriented-execution`, `experience-first`, `exhaust-the-design-space`, `build-the-lever`, `model-the-domain`, `boundary-discipline`, `type-system-discipline`, `make-operations-idempotent`, `migrate-callers-then-delete-legacy-apis`, `separate-before-serializing-shared-state`, `prove-it-works`, `fix-root-causes`, `sequence-verifiable-units`, `test-behavior-not-implementation`, `explain-the-number`, `guard-the-context-window`, `never-block-on-the-human`, `encode-lessons-in-structure`). |
| `grill-with-docs` | [mattpocock/skills](https://github.com/mattpocock/skills) | Interview to sharpen a plan, writing ADRs and a glossary as it goes. Uses `grilling` and `domain-modeling`. |
| `grilling` | mattpocock/skills | Stress-tests a plan or idea with a round-based interview. |
| `domain-modeling` | mattpocock/skills | Maintains `GLOSSARY.md` and ADRs. |
| `wayfinder` | mattpocock/skills | Plans work too big for one session as a map of decision tickets on the issue tracker, resolved one per session. First step of the pipeline wayfinder → `to-spec` → `to-tickets` → `implement`. Uses `grilling`, `domain-modeling`, `research`, and `prototype`. |
| `research` | mattpocock/skills | Answers a question from docs, APIs, or local resources and saves the findings; `wayfinder` runs it in subagents for research tickets. |
| `prototype` | mattpocock/skills | Builds a cheap, throwaway UI or logic prototype to react to before deciding. |
| `to-spec` | mattpocock/skills | Turns the conversation into a spec on the issue tracker. The repo must document its issue tracker (for example `docs/agents/issue-tracker.md`). |
| `to-tickets` | mattpocock/skills | Breaks a spec or plan into tracer-bullet tickets with blocking edges on the issue tracker. The repo must document its issue tracker (for example `docs/agents/issue-tracker.md`). |
| `implement` | mattpocock/skills | Implements a spec or tickets, then reviews the work. |
| `tdd` | mattpocock/skills | Red-green test-driven development. |
| `codebase-design` | mattpocock/skills | Deep-module vocabulary used by `tdd` and design work. |
| `improve-codebase-architecture` | mattpocock/skills | Scans a codebase for deepening opportunities, writes an HTML report, then grills through the one you pick. Uses `codebase-design`, `grilling`, and `domain-modeling`. |
| `teach` | mattpocock/skills | Stateful multi-session tutor: keeps a mission, lessons, reference sheets and learning records in the current directory. Run it yourself with `/teach <topic>`; agents can't trigger it. |
| `sentry-cli-fix-issues` | [BjornMelin/dev-skills](https://github.com/BjornMelin/dev-skills) | Investigates one Sentry issue with the `sentry` CLI: bounded evidence, a root-cause brief before edits, the smallest fix with a test, then verification. Resolves in Sentry only when asked. Needs an authenticated `sentry` CLI; its context helper needs Python 3.11+. Rank a backlog first, then run it per issue. |
| `show-me` | [humanlayer/skills](https://github.com/humanlayer/skills) | Explains the current topic visually: pseudocode, call trees, component or file trees, Mermaid, diffs, or one focused HTML page it opens for you. Run it yourself with `/show-me`; agents can't trigger it. |
| `catch-up` | [t3dotgg/tstack](https://github.com/t3dotgg/tstack) | Say "catch up" on an old thread: checks whether the work is still needed, then either closes and cleans it up or rebases it and gives a 15-second summary of where it stands. |
| `full-send` | t3dotgg/tstack | Say "full send": takes a change all the way to a merged PR unattended (prove, open, babysit, merge). Only merges when you say those words. |
| `full-stop` | t3dotgg/tstack | Say "full stop": same as `full-send` but stops when the PR is ready for you to merge. |
| `babysit-pr` | t3dotgg/tstack | Watches a PR through CI and review bots and fixes the real findings. Uses T3 Code's PR watcher, or its `scripts/pr-wait` (needs `python3`) elsewhere. |
| `takeover` | t3dotgg/tstack | Finishes someone else's PR, branch or agent thread and keeps their credit. |
| `modernize` | t3dotgg/tstack | Rebases an old PR and says honestly whether it should still exist. |
| `leaving-pr-comments` | t3dotgg/tstack | Formats GitHub comments an agent posts for you, with a note saying which model wrote it. Used by the other tstack skills. |
| `open-pr` | mine | Opens a PR when coding work is done, without being asked: checks, branch, commit, push, PR (fills the repo's template), link. Never merges. `~/.agents/AGENTS.md` tells every agent to use it. |
| `antigravity-cli` | mine | How to run Google's `agy` from another agent: one-shot runs, effort, permissions, follow-ups and sign-in. |

## Tools

`install.sh` also installs these CLIs when they're missing. They aren't vendored, and each one serves its own version-matched instructions, so `~/.agents/AGENTS.md` only tells agents when to reach for them.

| Tool | From | What it's for |
| --- | --- | --- |
| `agy` | [Antigravity CLI](https://antigravity.google/docs/getting-started?tab=cli) | Google's terminal coding agent, used for Gemini 4 Neon runs and second-opinion reviews (`agy -p "..." --model gemini-4-neon-high`). Installed with Google's install script into `~/.local/bin`; sign in once by running `agy`. |
| `cua-driver` | [trycua/cua](https://github.com/trycua/cua) ([docs](https://cua.ai/docs/cua-driver)) | Computer use: lets agents see and operate desktop apps on macOS, Windows and Linux in the background, through accessibility trees and screenshots, without taking over the mouse. `install.sh` installs it into `~/.local/bin`, links its skill (`cua-driver skills install`), and registers its MCP server with Claude Code, Codex and Antigravity. On macOS, grant Accessibility and Screen Recording once with `cua-driver permissions grant`. Update with `cua-driver update --apply`. |

From tstack I left out `file-pr` (`open-pr` does that job; where a tstack skill says `file-pr`, use `open-pr`), and `council` and `sol-loop` (`ponytail-review` covers review).

The three Fleet skills above follow Lauren Tan’s descriptions. They are independent implementations.

Upstream skills are copied from upstream instead of being added as submodules, so a fresh clone works offline with no extra steps. `sources.tsv` lists where each one comes from and `sources.lock` records each repository’s default revision. An optional fifth column in `sources.tsv` overrides it for a single entry.

## Layout

```
skills/       one directory per skill, each with a SKILL.md
agents/       Claude Code subagents the skills depend on
sources.tsv   upstream repo and path for every vendored skill and agent
sources.lock  upstream commit each copy was taken from
install.sh    links everything into place on the current machine
sync.sh       refreshes the copies from upstream (needs gh)
```

## Install

```sh
git clone https://github.com/Syed-Ahmed02/fleet.git ~/fleet
~/fleet/install.sh
```

`install.sh` symlinks everything back into the repo, so a `git pull` updates the machine:

Global instructions are private and not in this repo: they live in `~/.agents/AGENTS.md`, and `install.sh` links `~/.claude/CLAUDE.md`, `~/.codex/AGENTS.md` and `~/.gemini/GEMINI.md` (Antigravity CLI) to it.

| Repo path | Linked to |
| --- | --- |
| `skills/<name>/` | `~/.claude/skills/<name>`, `~/.agents/skills/<name>`, `~/.gemini/config/skills/<name>` |
| `agents/<name>.md` | `~/.claude/agents/<name>.md` |

It also keeps at least six months of agent history: 200 days of Claude Code transcripts (`cleanupPeriodDays`, 30 by default) and T3 Code usage (`usageHistoryRetentionDays`, 92 by default), and every Antigravity prompt (`historySize`). Longer periods are left alone. Codex keeps all its sessions, so it needs no setting.

Links to skills this repo no longer has are removed. If a target already exists and isn't a link into this repo, the script moves it to `~/.fleet-backups/<timestamp>/` first. Nothing is deleted, and you can safely run it again.

## Updating

On a machine:

```sh
cd ~/fleet && git pull
./install.sh   # only needed when a skill or agent is added or removed
```

A T3 Code task checks upstream skills and agents every Monday at 9 a.m. Toronto time and opens or updates a review PR when content changes. It runs outside this repository. Merging and pulling the changes remain manual. The three animation commands [retired upstream](https://github.com/emilkowalski/skills/pull/78) stay pinned so existing invocations keep working.

To pull new versions from upstream, run `./sync.sh`, review `git diff`, and commit. To add a skill, add a line to `sources.tsv` and run `./sync.sh`. Skills outside `sources.tsv` are my own; `sync.sh` leaves them alone. `sync.sh` also points `implement` and `tdd` at `ponytail-review`, because upstream's `code-review` isn't installed.

## License

My own files (the scripts, this README and Fleet-authored skills) are MIT. Each vendored skill keeps its upstream license in its own directory: MIT for Matt Pocock's, Emil Kowalski's, HumanLayer's, Ponytail, pstack, and tstack, and MIT as declared in its SKILL.md for `sentry-cli-fix-issues` (its upstream repo has no license file); Apache 2.0 for Anthropic's Frontend Design and Impeccable (which also includes a `NOTICE.md`). The Impeccable agents' license is in `agents/LICENSE.pbakaus_impeccable`.
