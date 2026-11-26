"""Guardrail: no NVIDIA kernel module or boot configuration changes.

Userspace NVIDIA packages, GPU detection and dotfile env settings are allowed.
"""
import re
import subprocess
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SUFFIXES = {".sh", ".bash", ".zsh", ".py", ".conf", ".preset", ".hook"}
BOOT = r"(mkinitcpio|modprobe|modules-load|modules=|grub|cmdline|loader/entries|dracut)"
FORBIDDEN = [re.compile(pattern, re.I) for pattern in (
    # module names and module options
    r"nvidia[-_](drm|modeset|uvm)",
    r"\bNVreg_",
    # packages that ship or build kernel modules
    r"\bnvidia(-open|-lts|-\d+xx)*-dkms\b",
    r"\bnvidia-(open|lts)\b",
    r"^\s*nvidia\s*$",
    # nouveau blacklisting
    r"(blacklist|install)\s+nouveau",
    r"nvidia_nouveau",
    # NVIDIA mixed with initramfs, modprobe or boot loader config
    rf"(nvidia|nouveau).*{BOOT}",
    rf"{BOOT}.*(nvidia|nouveau)",
)]


def violations(text):
    return [(number, line.strip()) for number, line in enumerate(text.splitlines(), 1)
            if not line.lstrip().startswith("#")
            and any(pattern.search(line) for pattern in FORBIDDEN)]


def scanned_files():
    listed = subprocess.run(
        ["git", "ls-files", "-z", "--cached", "--others", "--exclude-standard"],
        cwd=ROOT, check=True, capture_output=True, text=True).stdout
    for name in filter(None, listed.split("\0")):
        path = ROOT / name
        if name.startswith("tests/") or not path.is_file():
            continue
        if path.suffix in SUFFIXES:
            yield path
        elif not path.suffix:
            with path.open("rb") as handle:
                if handle.read(2) == b"#!":
                    yield path


class NvidiaGuardTests(unittest.TestCase):
    def test_repository_has_no_nvidia_kernel_changes(self):
        found = [f"{path.relative_to(ROOT)}:{number}: {line}"
                 for path in scanned_files()
                 for number, line in violations(path.read_text(errors="replace"))]
        self.assertEqual(found, [], "NVIDIA kernel changes:\n" + "\n".join(found))

    def test_guard_catches_kernel_changes(self):
        for line in (
            "  nvidia-dkms",
            "  nvidia-open-dkms",
            "  nvidia",
            "sudo sed -Ei 's/x/ nvidia nvidia_modeset)/' /etc/mkinitcpio.conf",
            'echo "options nvidia_drm modeset=1" | sudo tee file',
            "sudo sed -i 's/$/ nvidia-drm.modeset=1/' /etc/default/grub",
            'echo "blacklist nouveau" | sudo tee file',
            'NVEA="/etc/modprobe.d/nvidia.conf"',
            'execute_script "nvidia_nouveau.sh"',
        ):
            with self.subTest(line=line):
                self.assertTrue(violations(line))

    def test_guard_allows_userspace_and_detection(self):
        for line in (
            "  nvidia-settings",
            "  libva-nvidia-driver",
            'execute_script "nvidia.sh"',
            'lspci | grep -qi nvidia',
            'hl.env("LIBVA_DRIVER_NAME", "nvidia")',
            "sudo mkinitcpio -P",
        ):
            with self.subTest(line=line):
                self.assertEqual(violations(line), [])


if __name__ == "__main__":
    unittest.main()
