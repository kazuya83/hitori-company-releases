English | [日本語](README.ja.md)

# Hitori Company

<p align="center"><img src="img/icon-384.png" width="160" height="160" alt="Hitori Company app icon: one yellow person in front and three mint-green people behind"></p>

Hitori Company is a Mac and Windows app that gives you a team of AI agent employees.
In the office view, you can see each employee working at their desk and what they are doing right now.
Not sure who to add? Ask the HR AI, and it suggests candidates that fit your current team (role, standing instructions, and which agent to use).
A manager AI assigns the work. You set the goal, approve the plan, and check the results.

<p align="center"><img src="img/office.png" width="800" alt="The office view in Hitori Company: on a wooden floor, AI employees with name tags sit at desks grouped by team. A short speech bubble above one of them shows what they are working on, and a break area is at the lower right. Along the top are the number of members, how many are working, the number of open tasks, and the running projects."></p>
<p align="center"><img src="img/hr.png" width="800" alt="The hiring view: below the HR AI employee and the request box are an earlier request and three candidate cards for new AI employees. Each card shows a photo, name, role, which agent to use, and why it is suggested; the standing instructions are folded and open on click. All three are marked as hired."></p>

The face photos included with the app are of people who do not exist; they were made with AI.

Website: https://kazuya83.github.io/hitori-company-releases/

## Requirements

- A Mac running macOS (there is a separate .dmg for Apple silicon and for Intel), or a Windows 10 or 11 (64-bit) PC (from v0.1.1; there is a setup .exe)
- **AI agent**: Choose from Claude Code (the default), Codex CLI, Gemini CLI, and Cursor CLI for each employee. To use one other than Claude Code, turn it on under Agents in Settings. None of them is bundled with this app, so install the one you use yourself. AI usage fees are separate: you pay only for what you use with the API key or other credentials of your AI service. This app does not bill you.
- **git** (on Windows, [Git for Windows](https://gitforwindows.org/), which Claude Code also uses)
- **GitHub CLI (gh)**, signed in with `gh auth login`

> Claude Code is a product of Anthropic, Codex CLI of OpenAI, Gemini CLI of Google, and Cursor CLI of Anysphere (Cursor). Hitori Company is made by an individual developer and is not affiliated with any of these four companies.

## Install

In your Applications folder, the app is named **ひとりカンパニー** (Hitori Company in Japanese).

In this version (v0.1.1), the working folder is still named `~/AgentOffice` and the executable is still named `agent-office`. They will be renamed in a future version.

### Mac: recommended, install from Terminal (install.sh)

```bash
curl -fsSL https://raw.githubusercontent.com/kazuya83/hitori-company-releases/main/install.sh | bash
```

This downloads the latest version for your Mac (Apple silicon or Intel) and puts the app in your Applications folder.
The app is not signed or notarized by Apple, so install.sh removes the download flag (`com.apple.quarantine`) before installing it.

- To update, run the same command again. If the app is open, it quits, gets replaced, and opens again.
- To install a specific version:

  ```bash
  curl -fsSL https://raw.githubusercontent.com/kazuya83/hitori-company-releases/main/install.sh | bash -s -- --version 0.1.1
  ```

### Mac: install the .dmg by hand

1. Download the .dmg for your Mac from [Releases](https://github.com/kazuya83/hitori-company-releases/releases/latest).
   - Apple silicon (M1 or later): `hitori-company-<version>-mac-arm64.dmg`
   - Intel: `hitori-company-<version>-mac-x64.dmg`
2. Open the .dmg and move the app into your Applications folder.

To check that the .dmg you downloaded is correct, use `SHA256SUMS.txt` from the same release. Put it in the same folder as the .dmg and run this in Terminal:

```bash
cd ~/Downloads
shasum -a 256 -c SHA256SUMS.txt --ignore-missing
```

If the line for your .dmg says `OK`, the file is correct.

#### Opening the app for the first time (if you installed the .dmg by hand)

This app is distributed for free by an individual and is not signed or notarized by Apple. Because of this, macOS shows a warning and blocks the app the first time you open it. Please decide for yourself whether to open it.

On macOS 15 or later:

1. Try to open the app (a warning appears and the app does not open).
2. Choose Apple menu > System Settings > Privacy & Security, scroll down to Security, and click **Open Anyway** (this button is available for about an hour after you try to open the app).
3. Enter your login password and click OK.
4. In the next dialog, click Open.

After the first time, the app opens normally.
On macOS 15 or later, Control-click (right-click) > Open does not get past the warning.

On macOS 14, Control-click (right-click) the app in Finder, choose Open, and click Open in the next dialog. After the first time, the app opens normally.

Apple's instructions:
- [Open a Mac app from an unknown developer](https://support.apple.com/guide/mac-help/mh40616/mac)
- [Safely open apps on your Mac](https://support.apple.com/102445)
- [Open a Mac app from an unknown developer (macOS 14)](https://support.apple.com/guide/mac-help/mh40616/14.0/mac/14.0)

### Windows: install with the setup .exe

1. Download `hitori-company-<version>-windows-x64-setup.exe` from [Releases](https://github.com/kazuya83/hitori-company-releases/releases/latest).
2. Open the .exe you downloaded. If you see "Windows protected your PC", click **More info**, then **Run anyway** (this appears because the app is distributed for free by an individual and is not signed; please decide for yourself whether to run it).
3. Follow the setup steps. When it is done, you can open ひとりカンパニー (Hitori Company) from the Start menu.

To check that the .exe is correct, compare the value in `SHA256SUMS.txt` from the same release with the output of `Get-FileHash .\hitori-company-<version>-windows-x64-setup.exe` in PowerShell.
install.sh is for Mac only and is not used on Windows.

## Uninstall

### Mac

```bash
curl -fsSL https://raw.githubusercontent.com/kazuya83/hitori-company-releases/main/install.sh | bash -s -- --uninstall
```

This removes the app from your Applications folder. To remove it by hand, move the app to the Trash.

Your app data (AI employees, departments, and other settings) is not deleted. If you no longer need it, delete this folder yourself:

```
~/Library/Application Support/io.github.kazuya83.hitoricompany
```

### Windows

Open Settings > Apps > Installed apps, click "..." next to ひとりカンパニー (Hitori Company), and choose Uninstall.

Your app data is not deleted. If you no longer need it, delete `%APPDATA%\io.github.kazuya83.hitoricompany` yourself.

## Price

Free. There is no purchase and no monthly fee. All features are available.
(AI usage fees are separate. See Requirements.)

## Source code

The source code is at [https://github.com/kazuya83/hitori-company](https://github.com/kazuya83/hitori-company). It is under a custom license: you are free to view it, but you may not modify or redistribute it (see the LICENSE in that repository). This repository is for distributing the app and install.sh, and its LICENSE covers the distributed app and install.sh.

## Contact

For bug reports and feedback, please contact the author on X: [https://x.com/himatsukuri_kob](https://x.com/himatsukuri_kob)
