; ------------------------------------------------------------------------
;  Win11 Widgets for Rainmeter - Volume context menu
; ------------------------------------------------------------------------

[Rainmeter]
ContextTitle="Next output device"
ContextAction=[!CommandMeasure MeasureAudio "ToggleNext"][!UpdateMeasure MeasureAudio][!UpdateMeasure MeasureVolume][!Redraw]
ContextTitle2="Previous output device"
ContextAction2=[!CommandMeasure MeasureAudio "TogglePrevious"][!UpdateMeasure MeasureAudio][!UpdateMeasure MeasureVolume][!Redraw]
