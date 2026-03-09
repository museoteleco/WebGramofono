extends RigidBody3D
class_name SimplePickable

signal picked_up
signal dropped
signal entered_snap_zone(zone: Area3D)

@export var enabled: bool = false
@export var drag_height: float = 0.08
@export var outline: Node3D
@export var collision_margin: float = 0.02

var is_held: bool = false
var _original_freeze: bool = false
var _original_position: Vector3
var _drag_plane_y: float = 0.0


func _ready():
	_original_freeze = freeze
	_original_position = global_position
	_set_outline_visibility(false)

func _set_outline_visibility(value: bool):
	if outline:
		outline.visible = value

func set_interactable(value: bool):
	enabled = value
	_set_outline_visibility(value)

func set_outline_visible(value: bool):
	_set_outline_visibility(value)

func set_outline_color(color: Color):
	if not outline:
		return
	
	_set_shader_color_recursive(outline, color)

func _set_shader_color_recursive(node: Node, color: Color):
	if node is MeshInstance3D:
		var mesh_instance := node as MeshInstance3D
		
		for i in range(mesh_instance.get_surface_override_material_count()):
			var mat = mesh_instance.get_surface_override_material(i)
			if mat is ShaderMaterial:
				mat.set_shader_parameter("shell_color", color)
		
		if mesh_instance.mesh:
			for i in range(mesh_instance.mesh.get_surface_count()):
				var mat = mesh_instance.mesh.surface_get_material(i)
				if mat is ShaderMaterial:
					mat.set_shader_parameter("shell_color", color)
	
	for child in node.get_children():
		_set_shader_color_recursive(child, color)

func can_grab() -> bool:
	return enabled and not is_held

func on_grab():
	is_held = true
	_original_freeze = freeze
	freeze = true
	
	basis = Basis.IDENTITY
	
	_drag_plane_y = _original_position.y + drag_height
	_set_outline_visibility(false)
	picked_up.emit()

func on_release():
	is_held = false
	freeze = _original_freeze
	
	var snap_zone = _find_overlapping_snap_zone()
	if snap_zone and snap_zone.has_method("try_snap"):
		if snap_zone.try_snap(self):
			entered_snap_zone.emit(snap_zone)
			dropped.emit()
			return
	
	if enabled:
		_set_outline_visibility(true)
	
	dropped.emit()

func _find_overlapping_snap_zone() -> Area3D:
	var snap_zones: Array[Node] = []
	_find_snap_zones_recursive(get_tree().root, snap_zones)
	
	var nearest_zone: Area3D = null
	var nearest_dist: float = INF
	
	for zone in snap_zones:
		if zone is Area3D:
			
			var zone_enabled = zone.get("enabled") if "enabled" in zone else true
			
			if not zone_enabled:
				continue
			
			var snap_radius = _get_snap_zone_radius(zone)
			var dist = global_position.distance_to(zone.global_position)
			var is_overlapping = dist <= snap_radius
			
			if is_overlapping and dist < nearest_dist:
				nearest_dist = dist
				nearest_zone = zone
	
	return nearest_zone

func _get_snap_zone_radius(zone: Area3D) -> float:
	for child in zone.get_children():
		if child is CollisionShape3D:
			var shape = child.shape
			if shape is SphereShape3D:
				return shape.radius
			elif shape is BoxShape3D:
				# Use the smallest dimension as an approximation
				return min(shape.size.x, shape.size.y, shape.size.z) / 2.0
			elif shape is CylinderShape3D:
				return shape.radius
			
	return 0.1

func _find_snap_zones_recursive(node: Node, result: Array[Node]):
	if node is Area3D and node.has_method("try_snap"):
		result.append(node)
	for child in node.get_children():
		_find_snap_zones_recursive(child, result)

func on_drag(mouse_pos: Vector2, _start_mouse: Vector2, camera: Camera3D):
	if not is_held or not camera:
		return
	
	var from = camera.project_ray_origin(mouse_pos)
	var direction = camera.project_ray_normal(mouse_pos)
	
	if abs(direction.y) > 0.001:
		var t = (_drag_plane_y - from.y) / direction.y
		if t > 0:
			var target_pos = from + direction * t
			
			var safe_pos = _check_movement_collision(global_position, target_pos)
			global_position = safe_pos

func _check_movement_collision(from_pos: Vector3, to_pos: Vector3) -> Vector3:
	var space_state = get_world_3d().direct_space_state
	
	var query = PhysicsRayQueryParameters3D.create(from_pos, to_pos)
	query.exclude = [get_rid()]
	query.collision_mask = collision_mask
	
	var result = space_state.intersect_ray(query)
	
	if result:
		var hit_point = result.position
		var move_dir = (to_pos - from_pos).normalized()
		return hit_point - move_dir * collision_margin
	
	return to_pos
