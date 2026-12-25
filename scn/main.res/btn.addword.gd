extends BaseButton


signal AddWordSubmit(_stroke, _trans)
signal AddWordSubmitForced(_stroke, _trans)


var _Trans := ""
var _Stroke := ""

var _Regex := StrokeRegex.new()


func _VerifyInput() -> bool:
	if !_Trans || !_Stroke:
		return false
	return _Regex.IsValid(_Stroke)


func Clear():
	_Stroke = ""
	_Trans = ""


func SetStroke(_s: String) -> void:
	_Stroke = _s


func SetTrans(_t: String) -> void:
	_Trans = _t


func AddWordForced():
	if !_VerifyInput():
		return
	emit_signal("AddWordSubmitForced", _Stroke, _Trans)


func _ready():
	_Regex.name = "StrokeRegex"
	add_child(_Regex)


func _pressed():
	if !_VerifyInput():
		return
	emit_signal("AddWordSubmit", _Stroke, _Trans)
