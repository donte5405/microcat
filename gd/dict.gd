extends Node
class_name TranslateDict


signal NewLineBreakType(_lb) # { stroke: String, translation: String }
signal NewMaximumStrokeLength(_len)
signal NewTranslationDictionary(_dict)
signal NewWordAddedSuccessfully()
signal NewWordAddedConflict()
signal NewWordAddedConflictWith(_with)
signal WordRemovedSuccessfully()

const DICT_NAME = "dict.json"

var Translations := {}
var MaximumStrokeLength := 0


func Init():
	for _stroke in Translations:
		SetMaximumStrokeLength(_stroke)
		if Translations[_stroke].find("\n") > -1:
			emit_signal("NewLineBreakType", LineBreak.new(_stroke, Translations[_stroke]))


func SetMaximumStrokeLength(_stroke: String) -> int:
	var _len := max(_stroke.split("/").size(), MaximumStrokeLength)
	if _len > MaximumStrokeLength:
		MaximumStrokeLength = _len
		emit_signal("NewMaximumStrokeLength", _len)
	return MaximumStrokeLength


func GetDataDir(_filename: String = "") -> String:
	var appimage := OS.get_environment("APPIMAGE")
	if appimage != "" and OS.has_feature("standalone"):
		return appimage.get_base_dir().plus_file(_filename)
	return OS.get_executable_path().get_base_dir().plus_file(_filename)


func Translate(_stroke: String) -> String:
	return Translations.get(_stroke, "")


func AddWord(_stroke: String, _translation) -> bool:
	if Translations.has(_stroke):
		emit_signal("NewWordAddedConflict")
		emit_signal("NewWordAddedConflictWith", Translations[_stroke])
		return false
	emit_signal("NewWordAddedSuccessfully")
	return AddWordForced(_stroke, _translation)


func AddWordForced(_stroke: String, _translation) -> bool:
	Translations[_stroke] = _translation
	emit_signal("NewWordAddedSuccessfully")
	Save()
	return true


func RemoveWord(_stroke: String) -> bool:
	if Translations.has(_stroke):
		Translations.erase(_stroke)
		emit_signal("WordRemovedSuccessfully")
		Save()
		return true
	return false


func Save():
	var _file := File.new()
	var _path := GetDataDir(DICT_NAME)
	_file.open(_path, File.WRITE)
	_file.store_string(JSON.print(Translations, "\n"))
	_file.close()


func _ready():
	var _file := File.new()
	var _path := GetDataDir(DICT_NAME)
	if !_file.file_exists(_path):
		_file.open(_path, File.WRITE)
		_file.store_string("{}")
		_file.close()
	else:
		_file.open(_path, File.READ)
		var _res := JSON.parse(_file.get_as_text())
		if _res.error != OK:
			printerr(str("Failed to load file '", _path, "' :: ", _res.error_string, " at line ", _res.error_line))
			return
		Translations = _res.result
		emit_signal("NewTranslationDictionary", Translations)
		Init()
		print(str("Loaded dict. ", Translations.size(), " entries detected."))
