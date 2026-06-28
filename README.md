# oh-my-claude-stuck

**English** · [한국어](./README.ko.md)

> ### 💤 Ever wasted minutes not realizing Claude Code was stuck waiting for you?
> The moment it needs your approval or input, you get a macOS notification — click it and you're right back in the terminal.

A plugin that sends a macOS notification when Claude Code is **stuck waiting** for a permission approval or for your next input.

![Notification example](./assets/notification-example.png)

> ⚠️ **macOS only** — It relies on `osascript` / `terminal-notifier`, so it works on macOS only. No notifications are sent on Linux or Windows.

## How it works

It uses Claude Code's `Notification` hook. A notification fires in the following two states:

| notification_type   | Meaning                                       |
|---------------------|-----------------------------------------------|
| `permission_prompt` | Waiting for tool-use permission approval      |
| `idle_prompt`       | Idle, waiting for your next input             |

Because only these two types are matched (`matcher` in `hooks/hooks.json`), it stays quiet during normal work and **only notifies you when a response is actually needed**.

**Clicking the notification** moves focus back to the terminal app where Claude Code is running (VS Code / iTerm / Terminal, etc.). The app is detected automatically via the `__CFBundleIdentifier` that macOS sets, falling back to a mapping from `TERM_PROGRAM` when it is absent.

## Dependencies

- Click-to-focus requires [`terminal-notifier`](https://github.com/julienXX/terminal-notifier):
  ```bash
  brew install terminal-notifier
  ```
- If it is not installed, it automatically falls back to a plain `osascript` notification (the notification still appears, but click-to-focus won't work).

## Installation

### 1. Install from GitHub (recommended)

```bash
# Add this repo as a marketplace
claude plugin marketplace add dev-jonghoonpark/oh-my-claude-stuck

# Install
claude plugin install oh-my-claude-stuck@oh-my-claude-stuck-marketplace
```

### 2. Local development / testing

```bash
# One-off run
claude --plugin-dir /path/to/oh-my-claude-stuck

# Or add a local directory as a marketplace
claude plugin marketplace add /path/to/oh-my-claude-stuck
claude plugin install oh-my-claude-stuck@oh-my-claude-stuck-marketplace
```

> After installing, check the activation status from the `/plugin` menu.

## Customize

- Notification text / sound: edit `MESSAGE` and `sound name "Glass"` in `scripts/notify.sh`
  (available sounds: Basso, Glass, Ping, Pop, Hero, etc. in `/System/Library/Sounds`)
- Match targets: edit `matcher` in `hooks/hooks.json`
  (e.g. to be notified only for permission approvals, use `"permission_prompt"`)

## Structure

```
oh-my-claude-stuck/
├── .claude-plugin/
│   ├── plugin.json       # Plugin manifest
│   └── marketplace.json  # Local marketplace definition
├── hooks/
│   └── hooks.json        # Registers the Notification hook
├── scripts/
│   └── notify.sh         # Notification-sending script
└── README.md
```

## Support

If this plugin saved you from staring at a stuck terminal, consider sponsoring ☕

<a href="https://github.com/sponsors/dev-jonghoonpark"><img src="https://raw.githubusercontent.com/dev-jonghoonpark/github-style-button-image-generator/refs/heads/main/example/sponsor-button.png" alt="Sponsor" height="32"></a>
