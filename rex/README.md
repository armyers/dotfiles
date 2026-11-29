# Rex

Config for the [Rex](https://superlogical.com/rex/docs) terminal. `~/.config/rex` is a symlink to this directory.

| File             | Purpose                                                                        |
| ---------------- | ------------------------------------------------------------------------------ |
| `init.lua`       | Key bindings and custom actions (`rex config check`, then `rex config reload`) |
| `new-session.sh` | `cmd+shift+n`: name, directory (fzf over zoxide), layout, create and switch    |
| `layouts.json`   | Pane layouts for the `cmd+shift+n` picker; the first entry is the default      |
| `save-layout.py` | `cmd+shift+s`: save the active window's layout to `layouts.json`               |

Run `rex keymap` (or press `ctrl+shift+cmd+p`) to list the bindings.

## App settings

Some settings live in the Rex app, not in `init.lua`, so they need setting again on a new machine. Most can be set from a Rex terminal with a client action. Pass `value=true` or `value=false` explicitly: without `value`, these actions toggle or cycle the setting.

```sh
c=$(rex client ls --json | jq -r '[.clients[] | select(.info.kind == "app")][0].client_id')
s=client.setting

# Terminal: copy selected text to the clipboard
rex -C "$c" do $s.terminal.selection.copy_on_select value=true

# Interface: highlight the active pane's edges (color: accent, the default)
rex -C "$c" do $s.interface.active_panes.active_border value=true

# Interface: focus the pane under the pointer
rex -C "$c" do $s.interface.splits_focus.focus_follows_mouse value=true

# Notifications: show agent activity (Claude Code, Codex) without sounds
a=$s.notifications.activity
rex -C "$c" do $a.tab_activity value=true
rex -C "$c" do $a.system_notifications value=true
rex -C "$c" do $a.dock_badge value=true
rex -C "$c" do $a.sounds value=false
rex -C "$c" do $a.status_working tabs=true notifications=false dock_badge=false sound=false
rex -C "$c" do $a.status_blocked tabs=true notifications=true dock_badge=true sound=false
rex -C "$c" do $a.status_error tabs=true notifications=true dock_badge=true sound=false
rex -C "$c" do $a.status_done tabs=true notifications=true dock_badge=true sound=false

# Sidebar: show the activity view (toggles, so run it once)
rex -C "$c" do client.sidebar.activity.toggle
```

Set these by hand:

| Setting                  | Where                                              | Value                             | Why                                                                                                                 |
| ------------------------ | -------------------------------------------------- | --------------------------------- | ------------------------------------------------------------------------------------------------------------------- |
| Remote Control           | Settings, General                                  | On                                | Lets `new-session.sh` (and agents) switch the app with `rex -C <client> do session.select`                          |
| shift+cmd+n app shortcut | Command palette, "Change Shortcut…" on New Session | Cleared                           | Shortcuts set in the app outrank `init.lua`, so it would hide `cmd+shift+n`                                         |
| Rex notification sound   | macOS System Settings, Notifications, Rex          | "Play sound for notification" off | Rex's own sounds are off, but macOS plays one for each notification. Rex appears here after its first notification. |

> [!note]
> To check a setting, read the app's defaults: `defaults read com.superlogical.rex | grep -i <name>`. To find other settings, list them with `rex -C "$c" actions | grep client.setting`.

## Agents

Install Rex's skill and session-start hook into Claude Code, Codex and others once per account:

```sh
rex skill setup
rex skill status
```

The `Notification` and `Stop` hooks in `~/.claude/settings.json` send macOS notifications with `terminal-notifier`. They start with `[ -n "$REX_BLOCK" ] && exit 0`, so inside Rex only Rex's activity notifications fire.

## Shell integration

Rex doesn't inject shell integration the way Ghostty does. `oh-my-posh/config.omp.json` sets `"shell_integration": true`, so the prompt emits OSC 133 marks. Rex uses them for command-only triple-click selection and for jumping to the previous or next prompt.

## CLI

`~/bin/rex` is a symlink to the CLI inside the Rex server bundle:

```sh
ln -sf "$HOME/Library/Application Support/com.superlogical.rex/RexServer/Versions/Current/Rex Server.app/Contents/MacOS/rex" ~/bin/rex
```
