---
name: apple-reminders-urgent
description: >
  Add, check or change reminders in the macOS Reminders app (提醒事项) on this Mac, including turning on
  Urgent (the alarm that rings), which AppleScript alone cannot do. Use when the user asks to add a
  reminder, an urgent reminder, an alarm-style reminder, "加提醒", "Urgent 提醒", "会响闹铃的提醒", or to
  check whether a reminder is Urgent. Not for calendar events.
---

# Apple Reminders with Urgent

Runs on the Mac itself, not in a cloud session. Tested on macOS 27.2.1 only.

## Steps

1. **Look for existing reminders first**, by keyword, since the wording may differ from the request:
   ```bash
   osascript -e 'tell application "Reminders" to get {name, due date, id} of (reminders of default list whose name contains "KEYWORD" and completed is false)'
   ```
   Other lists: `osascript -e 'tell application "Reminders" to get name of lists'`.
   Same thing at the same time: do not add it again; turn on Urgent if it is off (step 3).
   Similar but a different time: tell the user. Do not edit or delete it without their yes.
2. **Add with Urgent on** (local time; an optional fourth argument names the list):
   ```bash
   osascript ~/.claude/skills/apple-reminders-urgent/scripts/add-urgent.applescript "Title" "Notes" "2030-01-15 10:00"
   ```
   It skips an open reminder with the same title and time. Prints title, time, `added` or
   `already there`, `urgent=1`, and the id.
3. **Read, set or clear Urgent** on an existing reminder (id from step 1 or 2):
   ```bash
   ~/.local/bin/set-urgent-reminder "x-apple-reminder://UUID" get    # or: on, off
   ```
4. **Read back and report** the time and the Urgent state. `urgent=1` is read back after saving.
   If the output says `URGENT NOT SET`, the reminder exists but will not ring as an alarm: say so.

## How it works

`set-urgent-reminder` calls Apple's private ReminderKit framework: `REMStore` fetches the reminder,
`REMSaveRequest updateReminder:` gives a change item, then
`urgentAlarmContext.setIsUrgentStateEnabledForCurrentUser:` and `saveSynchronouslyWithError:`.
The system service does the write. A macOS update can break it.

Rebuild if the program is missing:
```bash
clang -fobjc-arc -framework Foundation ~/.claude/skills/apple-reminders-urgent/scripts/set-urgent-reminder.m -o ~/.local/bin/set-urgent-reminder
```
Exit codes: 2 bad arguments, 3 framework missing, 4 reminder not found, 5 save failed, 6 did not read
back, 7 the framework changed. For 3 or 7, list the current method names with the Objective-C runtime
(search for "urgent"), fix the source, and test on a temporary reminder that you then delete.

## What does not work

- AppleScript has `priority` and `flagged` but no Urgent property. Priority is not Urgent.
- Importing a generated shortcut that contains `TTRCreateReminderAppIntent` (which has `isUrgent`) is
  refused: "contains features not supported on this device", even with only a title.
- Untested fallback: the older Shortcuts action `is.workflow.actions.addnewreminder` lists a
  `WFUrgent` parameter. The user can also build a shortcut by hand, or click ⓘ on the reminder and
  turn on Urgent.
- Never write to the Reminders SQLite files. Reading them with `?mode=ro` is fine for checking
  (`ZREMCDREMINDER.ZISURGENTSTATEENABLEDFORCURRENTUSER`).

## Traps

- `whose` queries can take 10 to 40 s on a list with hundreds of reminders. Use one filter per call and allow a minute.
- `rd` is a reserved word in AppleScript; do not use it as a variable.
- When building a date, set the day to 1 before the month, or the 31st can roll into the next month.
