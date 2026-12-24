import json
import os
import subprocess
import sys
import tempfile
import unittest

HOOK = os.path.join(os.path.dirname(os.path.abspath(__file__)), "memory-index.py")


def run(text, name="MEMORY.md", stdin=None):
    with tempfile.TemporaryDirectory() as home:
        folder = os.path.join(home, "memory")
        os.mkdir(folder)
        path = os.path.join(folder, name)
        with open(path, "w", encoding="utf-8") as file:
            file.write(text)
        data = json.dumps({"tool_input": {"file_path": path}}) if stdin is None else stdin
        return subprocess.run([sys.executable, HOOK], input=data, capture_output=True, text=True)


class MemoryIndex(unittest.TestCase):
    def test_small_index_is_quiet(self):
        done = run("- [Rule](rule.md)\n" * 100)
        self.assertEqual((done.returncode, done.stderr), (0, ""))

    def test_too_many_bytes(self):
        done = run(("- [Rule](rule.md) " + "x" * 300 + "\n") * 90)
        self.assertEqual(done.returncode, 2)
        self.assertIn("bytes", done.stderr)
        self.assertIn("lines over 200 characters: 1, 2", done.stderr)

    def test_too_many_lines(self):
        done = run("- [Rule](rule.md)\n" * 190)
        self.assertEqual(done.returncode, 2)
        self.assertIn("190 lines", done.stderr)

    def test_other_files_and_bad_input_are_ignored(self):
        self.assertEqual(run("x" * 50_000, name="note.md").returncode, 0)
        self.assertEqual(run("x", stdin="not json").returncode, 0)


if __name__ == "__main__":
    unittest.main()
