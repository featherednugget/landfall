extends Node

var _attachments: Dictionary

func _ready() -> void:
	print(' --- Registering Attachments --------------------------------------')
	_load_attachments("res://data/attachments/")
	
func _load_attachments(path:String):
	var dir = DirAccess.open(path)
	if dir == null:
		push_error("|ATTACHMENTS| Attachment directory: '%s' does not exist" % path)
	dir.list_dir_begin()
	var file_name = dir.get_next()
	while file_name != "":
		var full_path = path.path_join(file_name)
		if dir.current_is_dir() and file_name != "." and file_name != "..":
			_load_attachments(full_path)
		elif file_name.ends_with('.tres') or file_name.ends_with('.res'):
			var attachment = load(full_path)
			if attachment is AttachmentData:
				if attachment.id == &"":
					push_warning("|ATTACHMENTS| Attachment at %s has no ID, skipping" % full_path)
				elif _attachments.has(attachment.id):
					push_warning("|ATTACHMENTS| Duplicate item ID %s" % attachment.id)
				else:
					print("		Registered %s" % attachment.id)
					_attachments[attachment.id] = attachment
		file_name  = dir.get_next()
	
	dir.list_dir_end()

func get_attachment(id:StringName)->AttachmentData:
	return _attachments.get(id, null)
	
func list_attachments()->Array[AttachmentData]:
	var result:Array[AttachmentData] = []
	for sd in _attachments.values():
		result.append(sd)
	return result
