# AGY — Codex × Antigravity Desktop

AGY is an experimental Windows bridge connecting Codex with conversations in Antigravity Desktop.

> **Experimental:** Antigravity 2.35 can expose multiple clients. Sending is currently unverified on that version. Source and installation files are being prepared.

## Intended workflow

1. Install Antigravity Desktop and Codex, then sign in.
2. Run the AGY launcher and keep Antigravity open.
3. In Codex, specify a conversation UUID and a task.

```text
$agy استخدم المحادثة <UUID> في وضع conversation واسألها عن الخطوة التالية
```

For file or command work, explicitly request code mode and specify the workspace. Normal application approvals apply.

## Safety and compatibility

The launcher uses a local debugging connection and may restart Antigravity. Save your work first. The bridge depends on private application interfaces and may need changes after updates. Do not publish credentials, conversation contents, or debugging URLs in issues.

This is an unofficial community project.
