# NTXM Remote Desktop MCP

<div align="center">

**v1.0.2** · Windows 10 and 11 (64-bit) · Free to use

[Download for Windows](https://github.com/techxcelerate/remote-desktop-mcp/releases/latest/download/NTXM-Remote-Desktop-MCP-Setup-1.0.2-x64.exe) · [Latest release](https://github.com/techxcelerate/remote-desktop-mcp/releases/latest) · [ntxm.org](https://www.ntxm.org)

</div>

---

## What it is

NTXM Remote Desktop MCP turns your Windows PC into a remote MCP server. MCP (Model Context Protocol) is a standard way for AI assistants to connect to tools.

With the app installed and running, a connected AI can see your screen, click, type, run commands, read and write files, open apps, and watch for events. The gateway runs on your PC, requires your token, and can be stopped at any time.

This repository hosts releases and documentation. It does not contain the product source code.

## Screenshots

<p align="center">
  <img src="screenshots/system-check.png" alt="NTXM Remote Desktop MCP — System check" width="100%" />
  <br />
  <em>System check</em>
</p>

<p align="center">
  <img src="screenshots/connect-your-ai.png" alt="NTXM Remote Desktop MCP — Connect your AI" width="100%" />
  <br />
  <em>Connect your AI</em>
</p>

## Features

Version 1.0.2 includes 38 tools.

### See the desktop
- Take a screenshot of the full screen, one monitor, all monitors, or one window
- Crop a region of the screen
- Observe: get a screenshot, the foreground window, and the accessibility tree in one call
- Read UI elements, tables, and text from apps

### Use mouse and keyboard
- Move, click, double-click, right-click, drag, and scroll
- Type text, press keys, and use shortcuts
- Click and type into named UI elements or at screen positions
- Select options in dropdowns, lists, and tabs
- Run action sequences of up to 16 steps in one request, with a report of how many completed

### Windows and apps
- List, focus, minimise, maximise, restore, and close windows
- Open apps by name, path, URL, or Start menu search
- List and end running processes
- Wait for a UI element to appear or change

### Terminal
- Run PowerShell commands as the signed-in user
- Run CMD commands
- Commands run with normal user rights, not as administrator

### Files
- List folders, read text files, and write text files
- Keep a `.bak` backup when overwriting a file
- Quarantine a file by renaming it, with a recovery path
- Open and save files through app dialogs

### Clipboard
- Read, set, and clear the clipboard

### Watch events
- Subscribe to desktop events for an app or window: notifications, foreground changes, and UI changes
- Long-poll for new events and resume after reconnecting
- Check watcher health

## How it works

```text
Your PC
  NTXM Remote Desktop MCP app
    Gateway (port 8766, bearer token)
      Desktop engine (Windows MCP helper)
      Terminal, files, screenshot, mouse, keyboard
    Tailscale (private network + public Funnel address)
    OpenSSH Server (optional, for direct SSH)

Online AI client
  Connects to your public MCP address with your token
  Calls tools, gets results back
```

1. Install the app with the setup wizard or from the command line.
2. Setup checks each part: system, Tailscale, Tailscale login, OpenSSH, desktop engine, gateway, public access, autostart, and dashboard.
3. The gateway starts on port 8766 and requires a bearer token for every call.
4. Public access uses Tailscale Funnel, so the AI can reach your PC from outside your network without opening router ports.
5. Copy the address and token, or the ready-made setup prompt, into your AI client.
6. The AI calls tools. Every tool call appears in the live dashboard log.

Closing the app window leaves the gateway running. **Stop gateway** stops it for the current session. Autostart can start the gateway in the background when you sign in to Windows, reusing the same public address and token.

## Two ways to install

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

SHA-256 for version 1.0.2:

```text
8666dfc26958d44435cfeacccd77c333db70cf5cba96f3b2a697ae6d841d9558
```

## Linux server (Ubuntu / Debian)

Install with:

```sh
curl -fsSL https://raw.githubusercontent.com/techxcelerate/remote-desktop-mcp/main/install.sh | sh
```

(x86_64). Or download [`ntxm-remote_1.0.2-1_amd64.deb`](https://github.com/techxcelerate/remote-desktop-mcp/releases/download/v1.0.2/ntxm-remote_1.0.2-1_amd64.deb) from the [v1.0.2](https://github.com/techxcelerate/remote-desktop-mcp/releases/tag/v1.0.2) release and run `sudo apt install ./ntxm-remote_1.0.2-1_amd64.deb`. ARM64 (aarch64) build: coming soon.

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

**Tools on Linux:** `terminal.shell` (bash); `files.list`, `files.read`, `files.write`, `files.search`, `files.mkdir`, `files.move`, `files.copy`, `files.delete`, `files.quarantine`; `process.list`, `process.kill`; `system.info`; `service.status`. Desktop tools (screenshot, mouse, keyboard, windows) are Windows only.

Connect your AI the same way as on Windows: Streamable HTTP MCP URL plus bearer token.

## Connect your AI

1. Start the gateway and enable **Public access**.
2. Open **Connect your AI** and select your client.
3. Copy the setup prompt, or copy the address and bearer token separately.
4. Paste into your AI client's connector settings.

Keep the token private. Anyone with the address and token can use your desktop through the tools. Use **Regenerate** to create a new token.

## Use cases

- **Desktop tasks:** open apps, fill in forms, check results, and fix errors.
- **Development:** read project files, run builds and tests in PowerShell, and use your editor or IDE.
- **App testing:** launch desktop apps, interact with controls, and report bugs with screenshots.
- **Repetitive work:** copy between apps, fill in forms, and organise files.
- **Support:** let a trusted AI check settings, run diagnostic commands, and fix problems.
- **Monitoring:** subscribe to notifications and window changes instead of checking manually.
- **Browser tasks:** work in your browser with your existing sign-ins.
- **Files and data:** find files, read documents and logs, write reports, and move text through the clipboard.

## Safety and privacy

- No telemetry. The app does not send tool activity to ntxm.org.
- Every call requires your bearer token.
- Tools run as the signed-in Windows user, with normal rights, not as administrator.
- Settings stay on your PC in `%APPDATA%\NTXMRemoteDesktopMCP`.
- You can stop the gateway at any time. Stopping it ends the connection.
- Only connect AI clients you trust. A connected AI can do anything the tools allow, including running commands and reading files.
- Do not share your token publicly or in screenshots, or with people you do not trust.

## Requirements

- Windows 10 or Windows 11, 64-bit
- Internet connection for Tailscale and public access
- An AI client that supports remote MCP connectors
- A Tailscale account for login and the Funnel public address
- Optional: OpenSSH Server for direct SSH access

## Limits

- The PC must be on and signed in, and the gateway must be running.
- Desktop tools work in the signed-in user's session. They do not control the lock screen or other users' sessions.
- Some apps and protected screens may block automation or screenshots.
- Event watching depends on Windows notifications and accessibility events. Background apps may not always report events.
- Speed depends on your internet connection and the AI client.

## License

Proprietary and free to use. Not open source. © 2026 ntxm.org. See [LICENSE](./LICENSE).

Contact: [contact@ntxm.org](mailto:contact@ntxm.org) · [https://www.ntxm.org](https://www.ntxm.org)
