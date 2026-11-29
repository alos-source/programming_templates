# System Info & Traceability Format

Use these canonical formats across all Windows 11 desktop tools (.NET and Python) so status bars, clipboard output, and startup logs remain consistent.

## 1. Status Bar (Single-Line, Monospace)

```text
v1.2.0 • Build 2026.11.29.1400 • 9f8e7d6
```

- If the working tree was dirty at build time, append `-dirty` to the commit hash (`9f8e7d6-dirty`).
- Render the build-info segment in Monospace (`Cascadia Mono` or `Consolas`).
- Clicking the segment copies the full clipboard payload below and shows brief feedback (e.g., tooltip or temporary status message `"Systeminfo kopiert"`).

## 2. Clipboard Payload ("Systeminfo kopieren")

Include `Profile` / `Environment` only when the app actually supports functional profiles or target environments.

```text
App:         <AppName>
Version:     v1.2.0
Build:       2026.11.29.1400
Commit:      9f8e7d6
Built (UTC): 2026-11-29T14:00:00Z
Runtime:     Python 3.12.8 (PySide6 6.8.1)   # or: .NET 8.0.11 (WinUI 3)
OS:          Windows 11 (10.0.26100)
Profile:     <ProfileName>                   # optional, omit if unused
Config Dir:  %LocalAppData%\<AppName>\config
Log Dir:     %LocalAppData%\<AppName>\logs
```

- Never include secrets, API keys, tokens, or raw credentials.

## 3. Startup Log Line

Emit one structured info log line immediately after initializing logging:

```text
INFO Startup | app=<AppName> version=v1.2.0 build=2026.11.29.1400 commit=9f8e7d6 runtime="Python 3.12.8" os="Windows 11 10.0.26100" config_dir="..."
```
