# AGY — Codex × Antigravity Desktop

AGY is an experimental Windows bridge that helps Codex coordinate tasks with an Antigravity Desktop conversation. The bridge sends a request and waits locally for a response, allowing Codex to review the result.

> **Experimental:** Desktop integration relies on internal application interfaces. Connection and sending may fail when those interfaces change. The source is available as an archive, and the launcher has not been validated on a clean Windows installation.

## Requirements

- Windows, with internet access for first-time setup.
- Antigravity Desktop and Codex installed and signed in.
- Windows Package Manager (`winget`) if Python is not already installed.

## First-time setup

1. Save your work in Antigravity. The launcher may close Antigravity and stop its remaining processes, which can lose unsaved work.
2. Open [START-AGY.bat](START-AGY.bat), choose **Download raw file**, then save it to your computer.
3. Double-click the downloaded file. Windows may ask you to review the downloaded file before running it.
4. The launcher checks Python, attempts to install it with `winget` if needed, installs the AGY skills for the current user, opens Antigravity with a local debugging connection, and starts the bridge.
5. Wait for **AGY is ready**. Keep Antigravity open. If setup reports an error, see Troubleshooting below.

The local debugging connection can allow other processes running under your Windows account to control Antigravity while it is active. Close the debugging instance when finished.

## Starting again

Double-click the same `START-AGY.bat`. It checks the installation and attempts to reuse a ready bridge. Save your work first in case Antigravity needs to restart.

## Using AGY in Codex

Open Codex and invoke the skill with a task and the exact UUID of an existing Antigravity conversation:

```text
$agy Use conversation <UUID> in conversation mode. Ask for a concise plan for my task.
```

Replace `<UUID>` with the identifier for your conversation and describe your task. If your Antigravity conversation URL contains `/c/<UUID>`, copy the UUID after `/c/`. The launcher does not currently include a conversation picker.

For file or command work, explicitly request `code` mode and specify the workspace. Antigravity’s usual permissions and approvals still apply. Verify the resulting changes and tests.

## Troubleshooting

- **Bridge is not ready / multiple application clients:** the bridge could not identify a unique client. Sending is currently unverified in this situation.
- **Connection timeout:** check that Antigravity is open and the bridge is running. Restart the launcher after saving your work.
- **Missing application:** install and sign in to Antigravity Desktop and Codex before running the launcher.
- **Uncertain send:** check the conversation before retrying. Do not send the same task again until the existing message has been reconciled.
- **Installation or Python error:** ensure internet access and `winget` are available, then run the launcher again and include the error in your issue report.

## Privacy and project status

The bridge keeps request and conversation records locally. Do not share credentials, private conversation content, local debug URLs, or sensitive logs in public issues. This is an unofficial experimental community project.


## Source code

Download [AGY-GitHub-source.zip](AGY-GitHub-source.zip) and extract it to access the `agy` and `codex-antigravity-bridge` folders. From the extracted `AGY-GitHub` directory, run `python build_bat.py` to build the self-contained launcher. The source is published as an archive, not as browsable folders in this repository.
