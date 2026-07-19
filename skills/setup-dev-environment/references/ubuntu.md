# Ubuntu and WSL Ubuntu

- Treat native Ubuntu, Ubuntu server, Ubuntu desktop, and an active WSL Ubuntu shell as the same package-management platform.
- Require a normal user with `sudo` access.
- Run `platforms/ubuntu/install-or-update-all.sh` from the repository root.
- Install Docker Engine, Go, Python, and Node.js through the deterministic component scripts.
- Ask before running the optional CLI Environment script; default to no.
- On WSL, explain that Windows Terminal, fonts, and WSL lifecycle remain Windows Host responsibilities.
- On a remote Ubuntu server, explain that fonts and image protocols belong to the local SSH Terminal Emulator.
- When the CLI Environment is selected, apply the Starship `catppuccin-powerline` preset without overriding its default palette, disable the time module, and back up an existing configuration first.
- Recommend Windows Terminal when Ubuntu is running under WSL.
