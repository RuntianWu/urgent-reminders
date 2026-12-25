#!/bin/sh
# Builds set-urgent-reminder into ~/.local/bin.
# With --skill, also installs the agent skill into ~/.claude/skills.
set -e
cd "$(dirname "$0")"
command -v clang >/dev/null || { echo "Install the Command Line Tools first: xcode-select --install" >&2; exit 1; }
mkdir -p "$HOME/.local/bin"
clang -fobjc-arc -framework Foundation set-urgent-reminder.m -o "$HOME/.local/bin/set-urgent-reminder"
echo "Installed $HOME/.local/bin/set-urgent-reminder"
if [ "$1" = "--skill" ]; then
	d="$HOME/.claude/skills/apple-reminders-urgent"
	if [ -e "$d" ]; then echo "$d already exists; not changed" >&2; exit 1; fi
	mkdir -p "$d/scripts"
	cp skill/apple-reminders-urgent/SKILL.md "$d/"
	cp add-urgent.applescript set-urgent-reminder.m "$d/scripts/"
	echo "Installed the skill in $d"
fi
