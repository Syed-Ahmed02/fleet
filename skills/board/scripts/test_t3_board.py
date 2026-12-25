import importlib.machinery
import importlib.util
import json
import os
import sqlite3
import tempfile
import unittest
from datetime import datetime, timedelta, timezone

PATH = os.path.join(os.path.dirname(os.path.abspath(__file__)), "t3-board")
loader = importlib.machinery.SourceFileLoader("t3_board", PATH)
t3 = importlib.util.module_from_spec(importlib.util.spec_from_loader("t3_board", loader))
loader.exec_module(t3)

NOW = datetime.now(timezone.utc)


def pr(number, title="Fix the lamp", results=("SUCCESS",), **more):
    rollup = [{"name": f"check {n}", "conclusion": result, "startedAt": "2026-01-01T00:00:00Z"} for n, result in enumerate(results)]
    return {"number": number, "title": title, "url": f"https://example.com/{number}", "isDraft": False, "mergeable": "MERGEABLE",
            "mergeStateStatus": "CLEAN", "reviewDecision": "", "statusCheckRollup": rollup, "body": "", **more}


class Board(unittest.TestCase):
    def test_only_a_clean_green_pr_is_ready(self):
        self.assertIsNone(t3.holdup(pr(1)))
        self.assertEqual(t3.holdup(pr(1, results=("SUCCESS", "FAILURE"))), "checks failed")
        self.assertEqual(t3.holdup(pr(1, results=("SUCCESS", ""))), "checks still running")
        self.assertEqual(t3.holdup(pr(1, isDraft=True)), "draft")
        self.assertEqual(t3.holdup(pr(1, mergeable="CONFLICTING")), "conflicts with the base branch")
        self.assertEqual(t3.holdup(pr(1, reviewDecision="CHANGES_REQUESTED")), "changes requested")
        self.assertEqual(t3.holdup(pr(1, mergeStateStatus="BEHIND")), "GitHub says behind")

    def test_a_rerun_replaces_the_old_result(self):
        old = {"name": "test", "conclusion": "FAILURE", "startedAt": "2026-01-01T00:00:00Z"}
        new = {"name": "test", "conclusion": "SUCCESS", "startedAt": "2026-01-01T01:00:00Z"}
        self.assertEqual(t3.checks([new, old]), "green")
        self.assertEqual(t3.checks([old, new]), "green")

    def test_merge_all_leaves_out_prs_that_want_their_own_yes(self):
        text = t3.board([], {"a/b": [pr(1), pr(2, body="HANDS OFF\n\nWhy"), pr(3, title="End access (needs Sam's approval)"), pr(4)]})
        self.assertIn("reply: merge 1, 4\n", text)
        self.assertIn("needs its own yes: 2", text)

    def test_unreadable_repo_is_said_out_loud(self):
        text = t3.board([], {"a/b": None})
        self.assertIn("a/b could not be read", text)

    def test_threads(self):
        with tempfile.TemporaryDirectory() as folder:
            t3.DB = os.path.join(folder, "db.sqlite")
            db = sqlite3.connect(t3.DB)
            db.executescript("create table orchestration_v2_projection_threads(thread_id, payload_json);"
                             "create table orchestration_v2_projection_runtime_requests(thread_id, status);"
                             "create table orchestration_v2_projection_runs(thread_id, ordinal, status, requested_at, completed_at)")
            stamp = lambda hours: (NOW - timedelta(hours=hours)).isoformat().replace("+00:00", "Z")
            for name, more, runs in [
                ("failed", {}, [("completed", 9), ("failed", 1)]), ("old", {}, [("completed", 200)]), ("settled", {"settledAt": stamp(1)}, [("completed", 1)]),
                ("child", {"lineage": {"relationshipToParent": "subagent"}}, [("running", 1)]), ("asks", {}, [("running", 200)]),
            ]:
                db.execute("insert into orchestration_v2_projection_threads values (?, ?)", (name, json.dumps({"title": name, **more})))
                db.executemany("insert into orchestration_v2_projection_runs values (?, ?, ?, ?, ?)",
                               [(name, n, status, stamp(hours), None if status == "running" else stamp(hours)) for n, (status, hours) in enumerate(runs)])
            db.execute("insert into orchestration_v2_projection_runtime_requests values ('asks', 'pending')")
            db.commit()
            rows = {row["title"]: row for row in t3.threads(3)}
        self.assertEqual(set(rows), {"failed", "asks"})
        self.assertEqual(rows["failed"]["status"], "failed")
        self.assertTrue(rows["asks"]["asking"])


if __name__ == "__main__":
    unittest.main()
