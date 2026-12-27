; ------------------------------------------------------------------------
;  Win11 Widgets for Rainmeter - Layout Switcher context menu
; ------------------------------------------------------------------------

[Rainmeter]
ContextTitle="Auto-layout"
ContextAction=[!SetVariable LayoutNotice 0][!SetVariable RequestedAction 1][!SetVariable RequestedSetting 0][!UpdateMeasure MeasureRequestedAvailable][!UpdateMeasure MeasureLayoutDispatch]
ContextTitle2="Load Layout 1"
ContextAction2=[!SetVariable LayoutNotice 0][!SetVariable RequestedAction 1][!SetVariable RequestedSetting 1][!UpdateMeasure MeasureRequestedAvailable][!UpdateMeasure MeasureLayoutDispatch]
ContextTitle3="Load Layout 2"
ContextAction3=[!SetVariable LayoutNotice 0][!SetVariable RequestedAction 1][!SetVariable RequestedSetting 2][!UpdateMeasure MeasureRequestedAvailable][!UpdateMeasure MeasureLayoutDispatch]
ContextTitle4="-"
ContextTitle5="Save current as Layout 1"
ContextAction5=[!CommandMeasure MeasureSaveLayout1 "Run"]
ContextTitle6="Save current as Layout 2"
ContextAction6=[!CommandMeasure MeasureSaveLayout2 "Run"]
ContextTitle7="-"
ContextTitle8="Help"
ContextAction8=["#CURRENTPATH#Layout Switcher-Help.txt"]
