extends CanvasItem


const MAX_RESULT_COUNT := 100

signal SameSeachTextIssued(_txt)
signal InsertWindowActivated()
signal InsertWindowDeactivated()
signal SearchResultsUpdated(_txt)

export(Array, NodePath) var _RespectElements := []

var _PreviousSearch := ""
var _TranslationDictionary := {}


func _Respect():
	for _path in _RespectElements:
		var _item: CanvasItem = get_node(_path)
		if _item.visible:
			return true
	return false


func SetTranslationDictionary(_dict: Dictionary) -> void:
	_TranslationDictionary = _dict


func SetText(_string: String) -> void:
	if _Respect():
		return
	if _string == _PreviousSearch:
		emit_signal("SameSeachTextIssued", _string)
		Close()
		return
	_PreviousSearch = _string

	var _results := {}
	for _stroke in _TranslationDictionary:
		var _s: String = _stroke
		var _t: String = _TranslationDictionary[_s]
		if _s.find(_string) >= 0 || _t.find(_string) >= 0:
			_results[str(_s.similarity(_t), " ", _s)] = _s + " -> " + _t
	if _results.size() > MAX_RESULT_COUNT:
		var _new := {}
		var _keys := _results.keys()
		_keys.sort_custom(self, "_SortScore")
		for _i in MAX_RESULT_COUNT:
			var _k = _keys[_i]
			_new[_k] = _results[_k]
		_results = _new
	var _sorted := _results.values()
	_sorted.sort_custom(self, "_SortLength")
	emit_signal("SearchResultsUpdated", "\n".join(_sorted))


func Close():
	emit_signal("InsertWindowDeactivated")
	visible = false


func _SortScore(_a: String, _b: String) -> bool:
	return float(_a.split(" ")[0]) < float(_b.split(" ")[0])


func _SortLength(_a: String, _b: String) -> bool:
	return _a.length() < _b.length()


func _input(_e: InputEvent):
	if _Respect():
		return
	if _e.is_action_pressed("ui_cancel"):
		call_deferred("Close")
		return
	if _e.is_action_pressed("key_Insert") && !visible:
		emit_signal("InsertWindowActivated")
		visible = true
		return
