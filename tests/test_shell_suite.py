"""Pytest entry point: runs each tests/test_*.sh shell test (see run_all.sh)."""
import pathlib
import shutil
import subprocess

import pytest

TESTS = pathlib.Path(__file__).resolve().parent
SCRIPTS = sorted(TESTS.glob("test_*.sh"))
# Scripts that need the conereplay CLI installed (see run_all.sh).
NEEDS_CONEREPLAY = {"test_run.sh"}


@pytest.mark.parametrize("script", SCRIPTS, ids=[s.name for s in SCRIPTS])
def test_shell(script):
    if shutil.which("bash") is None:
        pytest.skip("bash not available")
    if script.name in NEEDS_CONEREPLAY and shutil.which("conereplay") is None:
        pytest.skip("conereplay not on PATH")
    result = subprocess.run(["bash", str(script)], capture_output=True, text=True)
    assert result.returncode == 0, result.stdout + result.stderr
