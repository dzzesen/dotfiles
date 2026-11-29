import os
import re
import shutil
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path


INSTALLER = Path(__file__).resolve().parents[1] / "install.sh"
MANAGERS = ("paru", "pnpm", "cargo")
INSTALL_CALL = re.compile(r"^install_(paru|pnpm|cargo) (\S+)$", re.MULTILINE)
STUB = """\
import os
import sys
from pathlib import Path

manager = Path(sys.argv[0]).name
args = sys.argv[1:]
if manager == "pnpm" and args == ["bin", "-g"]:
    print(os.environ["FAKE_PNPM_BIN"])
    sys.exit(0)
if manager == "cargo" and args == ["--version"]:
    sys.exit(9 if os.environ.get("FAKE_NO_CARGO") else 0)
expected = {"paru": ["-S", "--needed"], "pnpm": ["add", "--global"], "cargo": ["install", "--locked"]}
assert args[:-1] == expected[manager], (manager, args)
entry = f"{manager}: {args[-1]}"
print(f"call {entry}")
if entry == os.environ.get("FAKE_FAILURE"):
    sys.exit(47)
state = Path(os.environ["FAKE_INSTALLED"])
if entry in state.read_text().splitlines():
    print(f"already installed {entry}")
else:
    with state.open("a") as file:
        file.write(entry + "\\n")
"""


class InstallerTest(unittest.TestCase):
    def setUp(self) -> None:
        self.root = Path(self.enterContext(tempfile.TemporaryDirectory()))
        self.shims = self.root / "bin"
        self.shims.mkdir()
        self.installed = self.root / "installed"
        self.installed.touch()
        self.installer = self.root / INSTALLER.name
        shutil.copy2(INSTALLER, self.installer)
        self.entries = INSTALL_CALL.findall(self.installer.read_text())
        for manager in MANAGERS:
            shim = self.shims / manager
            shim.write_text(f"#!{sys.executable}\n{STUB}")
            shim.chmod(0o755)

    def run_installer(self, **overrides: str) -> subprocess.CompletedProcess[str]:
        env = {
            "HOME": str(self.root),
            "PATH": str(self.shims),
            "FAKE_INSTALLED": str(self.installed),
            "FAKE_PNPM_BIN": str(self.shims),
        }
        return subprocess.run(
            [str(self.installer)],
            cwd=self.root,
            env=env | overrides,
            text=True,
            capture_output=True,
            timeout=20,
        )

    def assert_attempts(
        self, result: subprocess.CompletedProcess[str], entries: list[tuple[str, str]]
    ) -> None:
        attempted = [
            line for line in result.stdout.splitlines() if not line.startswith("already installed ")
        ]
        expected = [
            line
            for manager, name in entries
            for line in (f"{manager}: {name}", f"call {manager}: {name}")
        ]
        self.assertEqual(attempted, expected)

    def test_full_sequence_without_package_lists(self) -> None:
        self.assertTrue(os.access(self.installer, os.X_OK))
        self.assertFalse((self.root / "packages").exists())
        self.assertEqual(len(self.entries), len(set(self.entries)))
        self.assertEqual(list(dict.fromkeys(manager for manager, _ in self.entries)), list(MANAGERS))
        self.assertEqual(self.entries, sorted(self.entries, key=lambda row: MANAGERS.index(row[0])))
        result = self.run_installer()
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assert_attempts(result, self.entries)

    def test_early_failure_stops_and_corrected_rerun_keeps_earlier_install(self) -> None:
        first, second = self.entries[:2]
        self.assertEqual(second[0], "paru")
        result = self.run_installer(FAKE_FAILURE=": ".join(second))
        self.assertEqual(result.returncode, 47, result.stderr)
        self.assert_attempts(result, self.entries[:2])
        self.assertEqual(self.installed.read_text().splitlines(), [": ".join(first)])
        rerun = self.run_installer()
        self.assertEqual(rerun.returncode, 0, rerun.stderr)
        self.assertIn(f"already installed {': '.join(first)}", rerun.stdout)
        self.assert_attempts(rerun, self.entries)
        self.assertEqual(self.installed.read_text().splitlines(), [": ".join(entry) for entry in self.entries])

    def test_failure_in_pnpm_or_cargo_stops_later_installations(self) -> None:
        for manager in ("pnpm", "cargo"):
            with self.subTest(manager=manager):
                index = next(idx for idx, entry in enumerate(self.entries) if entry[0] == manager)
                result = self.run_installer(FAKE_FAILURE=": ".join(self.entries[index]))
                self.assertEqual(result.returncode, 47, result.stderr)
                self.assert_attempts(result, self.entries[: index + 1])

    def test_missing_managers_are_checked_only_when_their_group_begins(self) -> None:
        for manager in MANAGERS:
            with self.subTest(manager=manager):
                shim = self.shims / manager
                shim.chmod(0o644)
                result = self.run_installer()
                shim.chmod(0o755)
                self.assertNotEqual(result.returncode, 0)
                self.assertIn(f"Missing {manager}", result.stderr)
                index = next(idx for idx, entry in enumerate(self.entries) if entry[0] == manager)
                self.assert_attempts(result, self.entries[:index])

    def test_pnpm_requires_an_existing_bin_directory_on_path(self) -> None:
        global_bin = self.root / "global-bin"
        paru_entries = [entry for entry in self.entries if entry[0] == "paru"]
        missing_dir = self.run_installer(FAKE_PNPM_BIN=str(global_bin))
        self.assertNotEqual(missing_dir.returncode, 0)
        self.assertIn("Create the pnpm global bin directory", missing_dir.stderr)
        self.assert_attempts(missing_dir, paru_entries)
        global_bin.mkdir()
        missing_path = self.run_installer(FAKE_PNPM_BIN=str(global_bin))
        self.assertNotEqual(missing_path.returncode, 0)
        self.assertIn("Add the pnpm global bin directory to PATH", missing_path.stderr)
        self.assert_attempts(missing_path, paru_entries)

    def test_cargo_requires_a_working_toolchain(self) -> None:
        result = self.run_installer(FAKE_NO_CARGO="yes")
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("No working Cargo toolchain", result.stderr)
        self.assert_attempts(result, [entry for entry in self.entries if entry[0] != "cargo"])

    def test_empty_group_does_not_need_its_manager_executable(self) -> None:
        original = self.installer.read_text()
        for manager in MANAGERS:
            with self.subTest(manager=manager):
                shim = self.shims / manager
                shim.chmod(0o644)
                self.installer.write_text(re.sub(rf"^install_{manager} \S+\n", "", original, flags=re.MULTILINE))
                result = self.run_installer()
                shim.chmod(0o755)
                self.assertEqual(result.returncode, 0, result.stderr)
                self.assert_attempts(result, [entry for entry in self.entries if entry[0] != manager])


if __name__ == "__main__":
    unittest.main()
