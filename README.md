# Urgent Reminders

Add Apple Reminders with **Urgent** turned on, from AppleScript, the command line or an AI agent.

Urgent makes a reminder ring like an alarm. AppleScript can set a reminder's priority and flag, but it has no Urgent property. This small tool fills that gap.

> **It uses a private Apple framework (ReminderKit).** Apple does not document or support it, and a macOS update can break it. Tested on macOS 27.2.1 only. If it stops working, your reminders are still added, and the scripts print `URGENT NOT SET` so you know to turn it on by hand.

## Install

You need a macOS version whose Reminders app has the Urgent switch, and Apple's Command Line Tools (`xcode-select --install`).

```sh
git clone https://github.com/RuntianWu/urgent-reminders.git
cd urgent-reminders
./install.sh
```

This builds one small program, `~/.local/bin/set-urgent-reminder`. The first time you use the scripts, macOS may ask to let them control Reminders.

## Use

**Script Editor:** open `Add urgent reminders.applescript`, edit the list at the top, press Run.

**Command line:** title, notes, local time, and optionally a list name.

```sh
osascript add-urgent.applescript "Call the dentist" "Ask about Tuesday" "2030-01-15 10:00"
```

Both skip an open reminder with the same title and time. They use your default list unless you name another.

**An existing reminder:** pass its AppleScript `id`.

```sh
~/.local/bin/set-urgent-reminder "x-apple-reminder://UUID" on   # or: off, get
```

**AI agents:** `./install.sh --skill` also installs a skill for Claude Code. For other agents, point them at [SKILL.md](skill/apple-reminders-urgent/SKILL.md), which has the steps, the checks and what does not work.

## How it works

AppleScript creates the reminder. The helper then loads ReminderKit, fetches the reminder by id, sets `isUrgentStateEnabledForCurrentUser` on its urgent alarm context, saves, and reads it back. The system's own reminders service does the write. Nothing edits the Reminders database directly, and the tool makes no network requests of its own.

## Why not Shortcuts?

Shortcuts has an Urgent option, and building a shortcut by hand may suit you better, since that is supported by Apple. Importing a generated shortcut file with the Create Reminder action was refused in testing, so it could not be shipped here.

## Uninstall

```sh
rm ~/.local/bin/set-urgent-reminder
```

If you installed the skill, also delete `~/.claude/skills/apple-reminders-urgent`.

## License

MIT. Not affiliated with Apple.
