"""Synthetic command-wrapper tests. No model, audio, or real CLI is used."""
import os
import shutil
import subprocess
import tempfile
import unittest
from pathlib import Path


SCRIPT = Path(__file__).with_name("run.sh")
MOCK = """#!/bin/bash
set -eu
count=0
if [[ -f "$MOCK_COUNT_FILE" ]]; then
  count=$(cat "$MOCK_COUNT_FILE")
fi
count=$((count + 1))
printf '%s' "$count" > "$MOCK_COUNT_FILE"
if [[ "$count" -eq "${MOCK_FAIL_AT:-0}" ]]; then
  printf 'synthetic failure\\n' >&2
  exit 17
fi
if [[ "${MOCK_SPECIAL:-0}" == 1 ]]; then
  printf 'alpha\\tbeta\\rgamma\\n'
else
  printf '[00:00.000 --> 00:01.000]  synthetic output\\n'
fi
"""


class RunnerTest(unittest.TestCase):
    def run_mock(self, fixture_count, fail_at=0, special=False, bad_name=None, directory=False):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            shutil.copyfile(SCRIPT, root / "run.sh")
            fixtures = root / "am-thanh"
            fixtures.mkdir()
            for index in range(fixture_count):
                # Empty path placeholders, never read by the mock.
                (fixtures / f"fixture-{index}.wav").touch()
            if bad_name is not None:
                bad = fixtures / bad_name
                bad.mkdir() if directory else bad.touch()
            bin_dir = root / "mock-bin"
            bin_dir.mkdir()
            mock = bin_dir / "whisper-cli"
            mock.write_text(MOCK, encoding="utf-8")
            mock.chmod(0o755)
            counter = root / "count.txt"
            env = dict(os.environ, PATH=str(bin_dir) + os.pathsep + os.environ["PATH"],
                       MODEL="placeholder-model", VAD="placeholder-vad",
                       MOCK_COUNT_FILE=str(counter), MOCK_FAIL_AT=str(fail_at),
                       MOCK_SPECIAL=str(int(special)))
            result = subprocess.run(["bash", str(root / "run.sh")], env=env,
                                    capture_output=True, text=True, timeout=10)
            count = int(counter.read_text()) if counter.exists() else 0
            return result, count

    def test_success_preserves_tsv_rows(self):
        result, count = self.run_mock(2)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(count, 12)
        expected = [
            f"{mode}\t{lang}\tfixture-{index}\t[synthetic output]"
            for mode in ("mac-dinh", "tat-moc-gio", "bat-bo-loc")
            for lang in ("vi", "en")
            for index in range(2)
        ]
        self.assertEqual(result.stdout.splitlines(), expected)

    def test_failed_command_is_not_a_success_or_partial_output(self):
        result, count = self.run_mock(2, fail_at=2)
        self.assertEqual(result.returncode, 17, result.stderr)
        self.assertEqual(count, 2)
        self.assertEqual(result.stdout, "")
        self.assertIn("synthetic failure", result.stderr)
        self.assertIn("Run failed:", result.stderr)

    def test_transcript_delimiters_cannot_split_tsv_rows(self):
        result, count = self.run_mock(1, special=True)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(count, 6)
        self.assertEqual(len(result.stdout.splitlines()), 6)
        for row in result.stdout.splitlines():
            self.assertEqual(row.split("\t")[-1], "[alpha beta gamma]")
            self.assertEqual(len(row.split("\t")), 4)

    def test_invalid_fixture_names_rejected_before_invocation(self):
        for bad_name, directory in (("bad\tname.wav", False), ("bad\nname.wav", False),
                                    ("bad\rname.wav", False), ("directory.wav", True)):
            with self.subTest(bad_name=bad_name):
                result, count = self.run_mock(1, bad_name=bad_name, directory=directory)
                self.assertEqual(result.returncode, 2, result.stderr)
                self.assertEqual(count, 0)
                self.assertEqual(result.stdout, "")
                self.assertIn("Invalid WAV fixture path", result.stderr)

    def test_missing_fixture_does_not_start_mock(self):
        result, count = self.run_mock(0)
        self.assertNotEqual(result.returncode, 0)
        self.assertEqual(count, 0)
        self.assertEqual(result.stdout, "")
        self.assertIn("No input fixtures", result.stderr)


if __name__ == "__main__":
    unittest.main()
