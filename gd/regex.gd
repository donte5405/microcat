extends Node
class_name StrokeRegex


const STROKE := "#?S?T?K?P?W?H?R?(?:(?=[AO*EU])A?O?\\*?E?U?F?R?P?B?L?G?T?S?D?Z?|-(?=[FRPBLGTSDZ])F?R?P?B?L?G?T?S?D?Z?)?"

var _StrokeRegex := RegEx.new()


func _ready():
	var _err := _StrokeRegex.compile("^(?=.)" + STROKE + "(?:/" + STROKE + ")*$")
	if _err != OK:
		push_error("Steno regex failed to compile.")
		return


func IsValid(_stroke: String) -> bool:
	return _StrokeRegex.search(_stroke) != null
