extends Marker3D
class_name AttachmentMarker

var attachment : Attachment

func _ready() -> void:
	if self.get_child_count() == 1:
		attachment = self.get_child(0)
	


func add_attachment(attachment_data:AttachmentData):
	if attachment:
		return
	attachment = attachment_data.scene.instantiate()
	add_child(attachment)

func remove_attachment():
	if !attachment:
		return
	attachment.queue_free()
	attachment = null
