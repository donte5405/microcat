extends Node
class_name StrokeParser


signal StrokePushed(_strokeLines)
signal StrokePopped(_strokeLines)

var LineBreakTypes := {}
var StrokeLines := [ [] ]


func Clear():
	StrokeLines = [ [] ]
	emit_signal("StrokePopped", StrokeLines)


func _StrokePushed():
	emit_signal("StrokePushed", StrokeLines)
	return true


func AddLineBreakType(_lb: LineBreak) -> void:
	LineBreakTypes[_lb.Stroke] = _lb


func Push(_stroke: String) -> bool:
	if _stroke == "*":
		return Pop()
	if LineBreakTypes.has(_stroke):
		var _lb: LineBreak = LineBreakTypes[_stroke]
		GetLineStrokes().push_back("|" + _lb.InsertBefore + "|")
		StrokeLines.push_back([])
		GetLineStrokes().push_back("|" + _lb.InsertAfter + "|")
		return _StrokePushed()
	GetLineStrokes().push_back(_stroke)
	return _StrokePushed()


func Pop() -> bool:
	var _s: Array = StrokeLines[StrokeLines.size() - 1]
	if _s.size() == 0:
		if StrokeLines.size() > 1:
			StrokeLines.pop_back()
		else:
			return false
	else:
		_s.pop_back()
	emit_signal("StrokePopped", StrokeLines)
	return true


func GetLineStrokes() -> Array:
	return StrokeLines[StrokeLines.size() - 1]


func GetStrokes() -> Array:
	var _arr := []
	for _strokes in StrokeLines:
		_arr.append_array(_strokes)
	return _arr
