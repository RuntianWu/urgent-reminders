-- Open in Script Editor, edit the list below, press Run.
-- Each line: {title, notes, year, month, day, hour, minute}   (local time)
-- An open reminder with the same title and time is not added again.
property reminderSpecs : {¬
	{"Call the dentist", "Ask about Tuesday", 2030, 1, 15, 10, 0}, ¬
	{"Leave for the airport", "Terminal 2", 2030, 1, 18, 14, 30}}

set report to ""
repeat with s in reminderSpecs
	set {t, n, y, m, d, hh, mm} to s
	set dueAt to current date
	set day of dueAt to 1
	set year of dueAt to y
	set month of dueAt to m
	set day of dueAt to d
	set time of dueAt to hh * 3600 + mm * 60
	tell application "Reminders"
		set theList to default list
		set state to "added"
		set theID to missing value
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
	set report to report & t & " | " & (dueAt as text) & " | " & state & " | " & u & linefeed
end repeat
return report
