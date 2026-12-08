# AGY — Codex × Antigravity Desktop

AGY is an experimental Windows bridge connecting Codex to conversations in Antigravity Desktop. It coordinates a task with a selected conversation and waits locally for the response.

> **Experimental status**: Antigravity 2.35 can expose multiple clients. Sending on that version remains unverified. Source and installation files are being prepared.

## Intended workflow

1. Install Antigravity Desktop and Codex, and sign in to both.
2. Run the AGY launcher and keep Antigravity open.
3. In Codex, provide the conversation UUID and your task:

```text
$agy Use conversation <UUID> in conversation mode and ask about the next step.
```

Use `code` mode only when you want Antigravity to work with files or commands, and specify the workspace. Antigravity’s normal approvals apply.

## Safety and compatibility

The launcher uses a local debugging connection and may restart Antigravity. Save your work first. The bridge depends on private application interfaces and may require changes after updates. Avoid publishing credentials, conversation contents, or debugging URLs in issues.

This is an unofficial community project.
