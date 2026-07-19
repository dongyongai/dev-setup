---
name: setup-dev-environment
description: Inspect, install, update, or rebuild a development environment on macOS, Windows with WSL Ubuntu, or native Ubuntu. Use when Codex needs to configure platform prerequisites, Docker or another container runtime, Go, Python, Node.js, Zsh, Starship, Yazi, Fastfetch, or related terminal settings through the dev-setup repository.
---

# Setup Development Environment

1. Detect the platform before selecting a workflow.
2. Read exactly one primary platform reference:
   - Read `references/ubuntu.md` for native Ubuntu or when already inside WSL Ubuntu.
   - Read `references/windows.md` for Windows Host setup; then use the Ubuntu workflow inside WSL.
   - Read `references/macos.md` for macOS.
3. Read `references/safety.md` before executing any installer.
4. Inspect existing versions and configuration before proposing changes.
5. Present the selected components, commands, configuration files, and manual steps.
6. Require explicit user agreement before changing the default Shell, modifying user configuration, enabling WSL or starting a new Colima VM.
7. Keep Zsh and related CLI configuration unselected by default.
8. Let the user enter `sudo` or administrator credentials manually. Never request, read, store, or echo credentials.
9. Execute the deterministic repository script for the detected platform. Use `scripts/run-installer.sh` on macOS, Ubuntu, or WSL; invoke the Windows PowerShell entry directly on Windows.
10. Verify only selected components and report backups, restart requirements, and unfinished GUI steps.

Do not install language runtimes twice on Windows. Treat Windows as the Host layer and install Go, Python, Node.js, Docker Engine, and Unix CLI tools inside WSL Ubuntu.
