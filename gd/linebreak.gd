extends Reference
class_name LineBreak


var Stroke := ""
var InsertAfter := ""
var InsertBefore := ""


func _init(_stroke: String, _translated: String) -> void:
	var _split := _translated.split("\n")
	InsertBefore = _split[0] + "}"
	InsertAfter = "{" + _split[1]
	Stroke = _stroke
