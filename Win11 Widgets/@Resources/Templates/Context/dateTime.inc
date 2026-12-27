; ------------------------------------------------------------------------
;  Win11 Widgets for Rainmeter - Date Time context menu
; ------------------------------------------------------------------------

[Rainmeter]
ContextTitle="12-hour time"
ContextAction=[!WriteKeyValue Variables TimeHourFormat "%#I" #DateTimeSettingsPath#][!WriteKeyValue Variables SuffixHidden 0 #DateTimeSettingsPath#][!Refresh]
ContextTitle2="24-hour time"
ContextAction2=[!WriteKeyValue Variables TimeHourFormat "%H" #DateTimeSettingsPath#][!WriteKeyValue Variables SuffixHidden 1 #DateTimeSettingsPath#][!Refresh]
ContextTitle3="Show seconds"
ContextAction3=[!WriteKeyValue Variables TimeSecondFormat ":%S" #DateTimeSettingsPath#][!Refresh]
ContextTitle4="Hide seconds"
ContextAction4=[!WriteKeyValue Variables TimeSecondFormat "" #DateTimeSettingsPath#][!Refresh]
