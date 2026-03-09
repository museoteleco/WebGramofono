extends Area3D
class_name SimpleSnapZone

signal object_snapped(object: Node3D)
signal object_removed(object: Node3D)

@export var enabled: bool = false
@export var snap_group: String = ""
@export var highlight_node: Node3D = null
@export var snap_position: Node3D = null

var snapped_object: Node3D = null


func _ready():
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	
	if highlight_node:
		highlight_node.visible = false

func set_active(value: bool):
	enabled = value
	
	if highlight_node:
		highlight_node.visible = value and snapped_object == null

func set_highlight_visible(value: bool):
	if highlight_node:
		highlight_node.visible = value

func set_highlight_color(color: Color):
	if not highlight_node or not highlight_node is MeshInstance3D:
		return
	
	var mesh_instance := highlight_node as MeshInstance3D
	
	var mat = mesh_instance.get_surface_override_material(0)
	if not mat:
		if mesh_instance.mesh and mesh_instance.mesh.get_surface_count() > 0:
			var original = mesh_instance.mesh.surface_get_material(0)
			if original:
				mat = original.duplicate()
				mesh_instance.set_surface_override_material(0, mat)
	
	if mat and mat is StandardMaterial3D:
		mat.albedo_color = color

func try_snap(object: Node3D) -> bool:
	if not enabled:
		return false
	
	if snapped_object != null:
		return false
	
	if not object.has_method("can_grab"):
		return false
	
	if snap_group != "" and not object.is_in_group(snap_group):
		return false
	
	_snap_object(object)
	return true

func _on_body_entered(body: Node3D):
	if not enabled:
		return
	
	if snapped_object != null:
		return
	
	if not body.has_method("can_grab"):
		return
	
	if snap_group != "" and not body.is_in_group(snap_group):
		return
	
	_snap_object(body)

func _on_body_exited(body: Node3D):
	if body == snapped_object:
		var old_object = snapped_object
		snapped_object = null
		object_removed.emit(old_object)
		
		if highlight_node and enabled:
			highlight_node.visible = true

func _snap_object(object: Node3D):
	snapped_object = object
	
	if snap_position:
		object.global_transform = snap_position.global_transform
	else:
		object.global_position = global_position
	
	if object.has_method("on_release") and object.has_method("is_held"):
		if object.is_held:
			object.on_release()
	
	object_snapped.emit(object)
	
	if highlight_node:
		highlight_node.visible = false

func has_object() -> bool:
	return snapped_object != null

func snap_object(object: Node3D):
	_snap_object(object)

func release_object() -> Node3D:
	var obj = snapped_object
	if obj:
		snapped_object = null
		object_removed.emit(obj)
	return obj

func clear():
	snapped_object = null
