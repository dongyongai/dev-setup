# Safety Rules

- Inspect the target script before execution when the repository revision is unfamiliar.
- Run Bash installers as a normal user; use `sudo` only inside reviewed platform scripts.
- Never pass credentials through flags, environment variables, files, or Agent messages.
- Back up existing configuration before replacement.
- Do not modify `.zshrc`, the default Shell, Starship, Yazi, or Fastfetch without explicit agreement.
- Explain that Docker Group membership on Ubuntu is effectively root-equivalent.
- On macOS, use Colima and do not install Docker Desktop or OrbStack.
- Stop and report when a reboot, reboot, graphical installer, or first-run authorization is required.
- Do not continue across a failed component or hide a nonzero exit status.
