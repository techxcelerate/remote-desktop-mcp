# NTXM Remote Desktop MCP

<a href="https://github.com/user-attachments/assets/2273b385-8849-4af9-a9c2-78fff9f47e52"><img src="screenshots/launch.gif" width="100%" alt="NTXM Remote Desktop MCP launch video"></a>

<p align="center"><a href="https://github.com/user-attachments/assets/2273b385-8849-4af9-a9c2-78fff9f47e52">▶ Watch the full launch video (2:15, with sound)</a></p>

<div align="center">

**v1.0.2** · Windows 10/11 and Linux servers (x86_64) · Free to use

[Windows installer](https://github.com/techxcelerate/remote-desktop-mcp/releases/latest/download/NTXM-Remote-Desktop-MCP-Setup-1.0.2-x64.exe) · [Linux install script](#linux-server-ubuntu--debian) · [Latest release](https://github.com/techxcelerate/remote-desktop-mcp/releases/latest) · [ntxm.org](https://www.ntxm.org)

</div>

---

## What it is

NTXM Remote Desktop MCP turns a **Windows PC** or a **Linux server** into a remote MCP server. MCP (Model Context Protocol) is a standard way for AI assistants to connect to tools.

With the gateway running and your token configured, a connected AI can run shell commands, read and write files, and—on Windows—control the desktop (screen, mouse, keyboard, windows, clipboard, UI automation). The gateway runs on your machine, requires your bearer token on every call, and can be stopped at any time.

This repository hosts releases and documentation. It does not contain the product source code.

## Screenshots

The GUI is Windows-only. Linux uses the command-line interface.

<p align="center">
  <img src="screenshots/system-check.png" alt="NTXM Remote Desktop MCP — System check" width="100%" />
  <br />
  <em>System check (Windows app)</em>
</p>

<p align="center">
  <img src="screenshots/connect-your-ai.png" alt="NTXM Remote Desktop MCP — Connect your AI" width="100%" />
  <br />
  <em>Connect your AI (Windows app)</em>
</p>

## Supported platforms

| Platform | Role | Install artifact | Details |
| -------- | ---- | ---------------- | ------- |
| **Windows 10/11** (64-bit) | GUI app + CLI; full desktop control | [`NTXM-Remote-Desktop-MCP-Setup-1.0.2-x64.exe`](https://github.com/techxcelerate/remote-desktop-mcp/releases/latest/download/NTXM-Remote-Desktop-MCP-Setup-1.0.2-x64.exe) | [Two ways to install](#install-on-windows) |
| **Linux x86_64** (Ubuntu 22.04/24.04, Debian 12) | CLI only; headless server | [`install.sh`](./install.sh) or [`ntxm-remote_1.0.2-1_amd64.deb`](https://github.com/techxcelerate/remote-desktop-mcp/releases/download/v1.0.2/ntxm-remote_1.0.2-1_amd64.deb) or [`ntxm-remote-linux-x86_64.tar.gz`](https://github.com/techxcelerate/remote-desktop-mcp/releases/download/v1.0.2/ntxm-remote-linux-x86_64.tar.gz) | [Linux server](#linux-server-ubuntu--debian) |

ARM64 Linux builds: coming soon.

## Features and tools

Version 1.0.2 includes 38 tools on Windows. Linux exposes a smaller CLI-focused set (see below).

### On both Windows and Linux

- **Shell:** PowerShell and CMD on Windows; `bash` on Linux (`terminal.shell` / terminal tools)
- **Files:** list folders, read and write text files, quarantine by rename (with a recovery path)
- **Gateway:** bearer token on every call; regenerate token; `gateway` start/stop/status/test
- **Network:** Tailscale install/login, Funnel public HTTPS MCP URL, publish/unpublish
- **Autostart:** start gateway in the background after sign-in (Windows) or via systemd (Linux)
- **Processes:** list and end processes

### Windows only (desktop session)

- Screenshots (full screen, monitor, window), crop, observe (screenshot + foreground window + accessibility tree)
- Mouse and keyboard (click, drag, scroll, shortcuts, UI-targeted input)
- Windows: list, focus, minimise, maximise, restore, close; open apps by name, path, URL, or Start search
- Clipboard read/set/clear
- UI Automation: read elements, tables, text; select controls; action sequences; wait for UI changes
- File open/save through app dialogs
- Watch desktop events (notifications, foreground/UI changes) with long-poll

### Linux extras (no desktop tools)

- **Files:** `files.mkdir`, `files.move`, `files.copy`, `files.delete`, `files.search`
- **System:** `system.info`, `service.status`

Desktop tools (screenshot, mouse, keyboard, windows, clipboard, UI automation, watch events) are not available on Linux.

## How it works

```text
Your machine (Windows PC or Linux server)
  NTXM Remote Desktop MCP (app on Windows, CLI on Linux)
    Gateway (port 8766, bearer token)
      Terminal and files (both platforms)
      Desktop engine on Windows only
    Tailscale (private network + public Funnel address)
    OpenSSH Server on Windows (optional, for direct SSH)

Online AI client
  Connects to your public MCP address with your token
  Calls tools, gets results back
```

1. Install for your platform (Windows wizard/CLI or Linux script/package).
2. On Windows, setup checks system, Tailscale, OpenSSH, desktop engine, gateway, public access, autostart, and dashboard. On Linux, use `ntxm-remote setup` and the commands in [Linux server](#linux-server-ubuntu--debian).
3. The gateway listens on port 8766 and requires a bearer token for every call.
4. Public access uses Tailscale Funnel so the AI can reach your machine from outside your network without opening router ports.
5. Copy the MCP URL and token (or the ready-made setup prompt on Windows) into your AI client.
6. The AI calls tools. On Windows, tool calls appear in the live dashboard log.

On Windows, closing the app window leaves the gateway running. **Stop gateway** stops it for the current session. Autostart can start the gateway when you sign in, reusing the same public address and token when configured.

On Linux, use `ntxm-remote service install` for a systemd unit on boot, or `autostart` for user-level startup—see [Linux server](#linux-server-ubuntu--debian).

## Install on Windows

Download [`NTXM-Remote-Desktop-MCP-Setup-1.0.2-x64.exe`](https://github.com/techxcelerate/remote-desktop-mcp/releases/latest/download/NTXM-Remote-Desktop-MCP-Setup-1.0.2-x64.exe) ([latest release](https://github.com/techxcelerate/remote-desktop-mcp/releases/latest)). A normal install does not need administrator rights. The same file installs the app either way.

### GUI

1. Double-click the setup EXE and follow the wizard.
2. Open **NTXM Remote Desktop MCP** from the Start menu.
3. Follow the steps on the left, one button per step.
4. On the Tailscale page, select **Install / detect**. The app checks for an existing installation, or downloads and verifies the official MSI before Windows asks for administrator approval.
5. Open **Connect your AI**, copy the setup prompt or the address and token, and paste them into your AI client.

### Command line

In PowerShell, from the folder that contains the setup EXE:

```powershell
$setup = ".\NTXM-Remote-Desktop-MCP-Setup-1.0.2-x64.exe"
& $setup start setup
& $setup doctor
& $setup network install
& $setup network login
& $setup desktop install
& $setup gateway start
& $setup gateway test
& $setup connection --show-token
```

`start setup` installs without opening the wizard, then prints the remaining steps. `connection --show-token` prints the address and the bearer token. Keep the token private.

After install, `ntxm-remote.exe` is in the install folder, `%LOCALAPPDATA%\Programs\NTXM Remote Desktop MCP`. Day-to-day commands:

```powershell
$cli = "$env:LOCALAPPDATA\Programs\NTXM Remote Desktop MCP\ntxm-remote.exe"
& $cli gateway status
& $cli gateway start
& $cli gateway stop
& $cli gateway test
& $cli connection
& $cli autostart on
& $cli autostart off
& $cli help
```

`gateway serve` runs the gateway in the foreground. `connection` shows the address without the token. Add `--show-token` only when you need to copy it.

SHA-256 for `NTXM-Remote-Desktop-MCP-Setup-1.0.2-x64.exe`:

```text
8666dfc26958d44435cfeacccd77c333db70cf5cba96f3b2a697ae6d841d9558
```

## Linux server (Ubuntu / Debian)

Install with:

```sh
curl -fsSL https://raw.githubusercontent.com/techxcelerate/remote-desktop-mcp/main/install.sh | sh
```

(x86_64). Or download [`ntxm-remote_1.0.2-1_amd64.deb`](https://github.com/techxcelerate/remote-desktop-mcp/releases/download/v1.0.2/ntxm-remote_1.0.2-1_amd64.deb) from the [v1.0.2](https://github.com/techxcelerate/remote-desktop-mcp/releases/tag/v1.0.2) release and run `sudo apt install ./ntxm-remote_1.0.2-1_amd64.deb`. Or use [`ntxm-remote-linux-x86_64.tar.gz`](https://github.com/techxcelerate/remote-desktop-mcp/releases/download/v1.0.2/ntxm-remote-linux-x86_64.tar.gz) from the same release. ARM64 (aarch64) build: coming soon.

The Linux server runs from the command line only (no screen required). Quick start:

```sh
ntxm-remote setup
ntxm-remote gateway start
ntxm-remote network install
ntxm-remote network login
```

`network login` prints a Tailscale link to open on any device. Or use `ntxm-remote network login --auth-key-file key.txt` with a Tailscale auth key (no browser). Then:

```sh
ntxm-remote network publish
ntxm-remote connection --show-token
sudo ntxm-remote service install --system --as $USER
```

`network publish` exposes a public HTTPS MCP URL via Tailscale Funnel. A new URL can take 2–3 minutes before HTTPS answers. `service install` starts the gateway on boot via systemd.

Other commands: `gateway status`, `gateway test`, `gateway stop`, token regenerate, `autostart on` / `autostart off`, `network status`, `network logout`, `network unpublish`, and `doctor`.

**Tools on Linux:** `terminal.shell` (bash); `files.list`, `files.read`, `files.write`, `files.search`, `files.mkdir`, `files.move`, `files.copy`, `files.delete`, `files.quarantine`; `process.list`, `process.kill`; `system.info`; `service.status`. Desktop tools (screenshot, mouse, keyboard, windows, clipboard, UI automation) are Windows only.

Connect your AI the same way as on Windows: Streamable HTTP MCP URL plus bearer token.

## Connect your AI

1. Start the gateway and enable public access (`Public access` in the Windows app, or `ntxm-remote network publish` on Linux).
2. On Windows, open **Connect your AI** and select your client. On Linux, run `ntxm-remote connection --show-token`.
3. Copy the setup prompt (Windows) or the MCP URL and bearer token.
4. Paste into your AI client's connector settings.

Keep the token private. Anyone with the address and token can use your machine through the tools allowed on that platform. Use **Regenerate** (Windows) or the token regenerate command (Linux) to create a new token.

## Use cases

- **Desktop tasks (Windows):** open apps, fill in forms, check results, and fix errors.
- **Servers (Linux):** run commands, inspect logs, manage files, and check service state on a headless host.
- **Development:** read project files and run builds and tests in PowerShell (Windows) or bash (Linux).
- **App testing (Windows):** launch desktop apps, interact with controls, and report bugs with screenshots.
- **Repetitive work (Windows):** copy between apps, fill in forms, and organise files.
- **Support:** let a trusted AI check settings, run diagnostic commands, and fix problems.
- **Monitoring (Windows):** subscribe to notifications and window changes instead of checking manually.
- **Browser tasks (Windows):** work in your browser with your existing sign-ins.
- **Files and data:** find files, read documents and logs, write reports; on Windows, move text through the clipboard.

## Safety and privacy

- No telemetry. The software does not send tool activity to ntxm.org.
- Every call requires your bearer token.
- Tools run as the configured user (signed-in Windows user or the Linux user you pass to `service install`), with normal rights—not as administrator/root unless you explicitly run elevated commands yourself.
- Settings stay on your machine (Windows: `%APPDATA%\NTXMRemoteDesktopMCP`; Linux: user configuration alongside the CLI).
- You can stop the gateway at any time. Stopping it ends the connection.
- Only connect AI clients you trust. A connected AI can do anything the tools allow on that platform, including running commands and reading files.
- Do not share your token publicly or in screenshots, or with people you do not trust.

## Requirements

- **Windows:** Windows 10 or Windows 11, 64-bit; signed-in user session for desktop tools
- **Linux:** x86_64 server on Ubuntu 22.04, Ubuntu 24.04, or Debian 12; SSH/shell access for setup
- Internet connection for Tailscale and public access
- An AI client that supports remote MCP connectors
- A Tailscale account for login and the Funnel public address
- Optional on Windows: OpenSSH Server for direct SSH access

## Limits

- The machine must be running and the gateway must be active. Windows desktop tools need an interactive signed-in session; they do not control the lock screen or other users' sessions. Linux has no desktop automation.
- Some Windows apps and protected screens may block automation or screenshots.
- Event watching (Windows) depends on notifications and accessibility events; background apps may not always report events.
- Speed depends on your internet connection and the AI client.

## License

Proprietary and free to use. Not open source. © 2026 ntxm.org. See [LICENSE](./LICENSE).

Contact: [contact@ntxm.org](mailto:contact@ntxm.org) · [https://www.ntxm.org](https://www.ntxm.org)
