extends Resource
class_name PlayerData

var health_component:HealthComponent
var hitbox_component:HitboxComponent
var inventory : Inventory
var node: Player
var ui:PlayerUI
var primary_base#:Nexus
var attachments:Array[AttachmentData] = []
var attachment_manager:PlayerAttachments
