# macOS

- Require a normal macOS user and Xcode Command Line Tools.
- Run `platforms/macos/install-or-update-all.sh`.
- Use Homebrew for stable Go, Python, Node.js, and CLI packages.
- Install and update Colima, Docker CLI, and Docker Compose through Homebrew.
- Use Colima as the only macOS Docker runtime; do not install Docker Desktop or OrbStack.
- Ask before installing the CLI Environment or changing `.zshrc`; default to no.
- Apply the Starship `catppuccin-powerline` preset without overriding its default palette and disable the time module; back up an existing configuration first. Keep Yazi on its default configuration.
- Install Maple Mono NF through Homebrew Cask only when CLI Environment is selected.
- Remind the user to select the font in the Terminal Profile.
- Recommend Ghostty or Muxy as the macOS Terminal Emulator and leave installation as a documented manual choice.
