extends Node

const DEFAULT_LOCALE := "zh_CN"
const TRANSLATION_CSV := "res://localization/translations.csv"


func _ready() -> void:
	_load_csv_translations()
	TranslationServer.set_locale(DEFAULT_LOCALE)


func set_locale(locale: String) -> void:
	TranslationServer.set_locale(locale)


func current_locale() -> String:
	return TranslationServer.get_locale()


func text(key: String) -> String:
	return tr(key)


func _load_csv_translations() -> void:
	if not FileAccess.file_exists(TRANSLATION_CSV):
		push_warning("Translation CSV not found: %s" % TRANSLATION_CSV)
		return
	var file := FileAccess.open(TRANSLATION_CSV, FileAccess.READ)
	if file == null:
		push_warning("Failed to open translation CSV: %s" % TRANSLATION_CSV)
		return
	var header := file.get_csv_line()
	if header.size() < 2:
		return
	var translations := {}
	for column in range(1, header.size()):
		var locale := str(header[column])
		var translation := Translation.new()
		translation.set_locale(locale)
		translations[locale] = translation
	while not file.eof_reached():
		var row := file.get_csv_line()
		if row.size() < 2:
			continue
		var key := str(row[0])
		if key == "":
			continue
		for column in range(1, min(row.size(), header.size())):
			var locale := str(header[column])
			var value := str(row[column]).replace("\\n", "\n")
			if translations.has(locale):
				translations[locale].add_message(key, value)
	for translation in translations.values():
		TranslationServer.add_translation(translation)
