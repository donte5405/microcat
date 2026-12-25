extends BaseButton


signal RemoveWordSubmit(_stroke)

var _Stroke := ""


func Clear():
	_Stroke = ""


func SetStroke(_s: String) -> void:
	_Stroke = _s


func RemoveWord():
	if !_Stroke:
		return
	emit_signal("RemoveWordSubmit", _Stroke)
