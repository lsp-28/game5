extends SceneTree

const IMAGE_PATHS := [
	"res://assets/art/backgrounds/intro/intro_page_1_march.png",
	"res://assets/art/backgrounds/intro/intro_page_2_camp.png",
	"res://assets/art/backgrounds/intro/intro_page_3_ruins.png",
]


func _init() -> void:
	for path in IMAGE_PATHS:
		var image := Image.new()
		var err := image.load(path)
		if err != OK:
			print("INTRO_IMAGE_FAIL path=%s err=%d" % [path, err])
			continue
		print("INTRO_IMAGE_OK path=%s size=%s" % [path, str(image.get_size())])
	quit()
