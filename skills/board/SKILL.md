---
name: board
description: >
  Show every T3 Code thread and open pull request on this computer in one page: what waits for a yes,
  what stopped, what is running. Use when the user asks "status?" about more than this thread, "what's
  left", "are they all merged", "what can I merge", or says "merge them" without naming which.
---

# Board

Run `scripts/t3-board` from this skill's directory (`--days 7` looks further back, `--repo owner/name` adds a repo).
It only reads. It takes about 10 seconds.

- Answer the question first, in one line, from what it printed. Then give only the exceptions.
- When PRs are ready, ask once for all of them, with the "merge 12, 14, 15" line it prints. A yes covers exactly
  the PRs in that line. PRs under "needs its own yes" are asked about by name, never in the bulk line.
- It shows that a PR is green and mergeable, not that the change is right. Say so if the user asks whether it was tested.
- To see whether something merged is live, check the deployment. Merged does not mean released.
- For a thread stopped by an error, offer to send it "Continue where you left off."
- `Could not read` means those PRs are unknown, not that there are none.
