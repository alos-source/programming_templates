# Programming Templates & Antigravity Skills

A collection of lightweight script templates, vibe-coding prompts, and reusable **Antigravity Skills** for Windows 11 development (Python, PowerShell, .NET, and Batch).

## Directories

- `skills/` — Modular Antigravity skills (`SKILL.md`, templates, examples, and helper scripts) for Python, PowerShell, testing, and Windows 11 desktop apps.
- `scripts/` — Automation helpers, including `Sync-GlobalSkills.ps1` to link `skills/` into `~/.gemini/config/skills/` via NTFS junctions.
- `python/` — PEP-723 Python script template (`uv`), `.env.example`, and documentation.
- `powershell/` — PowerShell (`.ps1`) script template (PS 5.1 & 7+ compatible) and helper wrapper.
- `batch/` — Windows Batch (`.bat`) template and usage notes.
- `vibe-coding-templates.md` — Standalone prompt templates for non-Antigravity chats.

## Quick start

```powershell
# Run the Python template with uv (resolves PEP-723 dependencies automatically)
uv run python\python_template.py

# Run the PowerShell template
.\powershell\powershell_template.ps1 -ComputerName localhost

# Run the Batch template
.\batch\batch_template.bat
```

## Agent Skills (Antigravity & GitHub Copilot)

The `skills/` folder follows the open Agent Skills standard (`<skill-name>/SKILL.md`) and works with both **Antigravity** (`~/.gemini/config/skills/`) and **GitHub Copilot** (`~/.copilot/skills/`). To link all skills from this repo into your global configs (no admin privileges required):

```powershell
# Preview changes for both Antigravity and GitHub Copilot
.\scripts\Sync-GlobalSkills.ps1 -Force -WhatIf

# Link into both Antigravity and GitHub Copilot (default: -Target All)
.\scripts\Sync-GlobalSkills.ps1 -Force

# Or target a single tool
.\scripts\Sync-GlobalSkills.ps1 -Target Copilot
```

- `python-project-standards` — `uv`, PEP 723, typing, Sphinx docstrings, `.env` / `%LocalAppData%` config, logging.
- `python-testing-strategy` — `pytest` by default, Robot Framework only for larger E2E/acceptance suites.
- `powershell-scripting-standards` — `Set-StrictMode`, `$ErrorActionPreference`, `$LASTEXITCODE`, `ShouldProcess`, ReparsePoint-safe deletion, PS 5.1/7+ compatibility.
- `win11-desktop-ui-audit` — Win11 layout, active navigation state, copyable build info in status bar, non-blocking async workers, `%LocalAppData%` persistence.
- `win11-build-packaging` — Automated version/Git-hash injection (`.NET` & Python), `PerMonitorV2` High-DPI manifest, reproducible packaging.

## Contributing

- Keep templates minimal, English-commented, and aligned with the rules in `skills/`.
- Never commit real `.env` files or log artifacts; use `.env.example` for placeholders.
