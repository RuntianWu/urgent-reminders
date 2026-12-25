-- osascript add-urgent.applescript "title" "notes" "YYYY-MM-DD HH:MM" ["list name"]
-- Time is this Mac's local time. Skips an open reminder with the same title and time.
on run argv
	if (count of argv) < 3 then error "usage: add-urgent.applescript title notes 'YYYY-MM-DD HH:MM' [list]"
	set {t, n, w} to {item 1 of argv, item 2 of argv, item 3 of argv}
	set dueAt to current date
	set day of dueAt to 1
	set year of dueAt to (text 1 thru 4 of w) as integer
	set month of dueAt to (text 6 thru 7 of w) as integer
	set day of dueAt to (text 9 thru 10 of w) as integer
	set time of dueAt to ((text 12 thru 13 of w) as integer) * 3600 + ((text 15 thru 16 of w) as integer) * 60
	set theID to missing value
	set state to "added"
	tell application "Reminders"
		if (count of argv) > 3 then
			set theList to list (item 4 of argv)
		else
			set theList to default list
		end if
		repeat with r in (get reminders of theList whose name is t and completed is false)
			if due date of r is dueAt then
				set theID to id of r
				set state to "already there"
			end if
		end repeat
		if theID is missing value then
			set theID to id of (make new reminder at end of reminders of theList with properties {name:t, body:n, due date:dueAt, remind me date:dueAt})
			delay 1
		end if
	end tell
	try
		set u to do shell script "\"$HOME/.local/bin/set-urgent-reminder\" " & quoted form of theID & " on"
	on error msg
		set u to "URGENT NOT SET: " & msg
	end try
	return t & " | " & (dueAt as text) & " | " & state & " | " & u & " | " & theID
end run
