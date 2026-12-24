#!/usr/bin/env python3
"""Claude Code PostToolUse hook: tell the agent when a memory index it just edited is too big to load.

Claude Code loads only the first 200 lines and about 24 KB of a project's MEMORY.md and drops the rest,
so a long index hides its last notes from every new session. Exit code 2 shows stderr to the agent.
"""
import json
import os
import re
import sys

MAX_BYTES = 22_000
MAX_LINES = 180
MAX_NOTE = 200


def problems(text):
    lines = text.splitlines()
    size = len(text.encode())
    found = []
    if size > MAX_BYTES:
        found.append(f"it is {size:,} bytes, and past about 24,000 the rest is not loaded (keep it under {MAX_BYTES:,})")
    if len(lines) > MAX_LINES:
        found.append(f"it has {len(lines)} lines, and past 200 the rest is not loaded (keep it under {MAX_LINES})")
    if found:
        long = [n for n, line in enumerate(lines, 1) if len(re.sub(r"\]\([^)]*\)", "]", line)) > MAX_NOTE]
        if long:
            found.append(f"lines over {MAX_NOTE} characters: {', '.join(map(str, long[:15]))}")
    return found


def main():
    try:
        path = json.load(sys.stdin).get("tool_input", {}).get("file_path", "")
    except (ValueError, AttributeError):
        return 0
    if not re.search(r"[/\\]memory[/\\]MEMORY\.md$", path) or not os.path.isfile(path):
        return 0
    with open(path, encoding="utf-8", errors="replace") as file:
        found = problems(file.read())
    if not found:
        return 0
    print(
        f"{path} is too big to load in full: {'; '.join(found)}. Shorten lines to the rule or trap itself and leave out "
        "PR status and dates. Don't delete a note or its line without the user's OK.",
        file=sys.stderr,
    )
    return 2


if __name__ == "__main__":
    sys.exit(main())
