# Windows Host and WSL

- Use Windows PowerShell or PowerShell 7 for the Host layer.
- Run `platforms/windows/install-or-update-all.ps1`.
- Use WinGet to install or update Windows Terminal.
- Recommend Windows Terminal as the Windows Terminal Emulator.
- Ask before enabling or installing WSL Ubuntu because the action may require elevation and restart.
- After Ubuntu user creation, invoke the Ubuntu installer inside WSL only with explicit agreement.
- Do not install duplicate Windows-native Go, Python, Node.js, or Docker Engine by default.
- Tell the user to install Maple Mono NF on Windows and select it in the Windows Terminal Ubuntu Profile.
- Recommend storing projects under `~/workspace` in the WSL filesystem.
- When the WSL CLI Environment is selected, use the Starship `catppuccin-powerline` preset with its default palette and disable the time module.
