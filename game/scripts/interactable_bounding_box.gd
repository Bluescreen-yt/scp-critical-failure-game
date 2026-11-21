extends Control

@export var interaction_ray :InteractionRay = null ## current AABB

var currently_hovered_component :InteractComponent = null
var last_rect := Rect2()
var last_color := Color.TRANSPARENT
var last_width := 0.

var last_interactions := []

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if interaction_ray==null:
		push_error("NO INTERACTIONRAY SET!")
	
	interaction_ray.hovered_over_interactable.connect(update_bounding_box)
	interaction_ray.unhovered_over_interactable.connect(func(x): currently_hovered_component = null)


func update_bounding_box(interaction_component: InteractComponent):
	currently_hovered_component = interaction_component


func _physics_process(delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	var target_rect = Rect2()
	var target_color = Color.from_string("#ffffff55", Color.WHITE)
	var target_width = 5
	
	if currently_hovered_component!=null:
		var cam :Camera3D = get_viewport().get_camera_3d() # get current camera
		
		var rect_global_transform = currently_hovered_component.global_transform
		var currently_hovered_AABB = currently_hovered_component.get_local_bounding_box()
		
		var min_vec = Vector2.INF
		var max_vec = -Vector2.INF
		
		for i in 8: # for every of 8 vertexes
			var point_3D :Vector3= rect_global_transform*currently_hovered_AABB.get_endpoint(i) # get the 3D pos of vertex
			if cam.is_position_behind(point_3D): # check if point is behind camera
				continue
			
			var point2D := cam.unproject_position(point_3D) # convert 3D point to 2D space on screen
			min_vec = min_vec.min(point2D) # pos
			max_vec = max_vec.max(point2D) # size
		
		target_rect.position = min_vec
		target_rect.size = max_vec-min_vec
		target_rect = target_rect.grow(10) # grow rect so it's slightly bigger
	else:
		target_rect = Rect2(get_viewport_rect().size/2, Vector2())
		target_rect = target_rect.grow(2)
		target_color = Color.from_string("#ffffff25", Color.WHITE)
		target_width = 1
	
	var rect := Rect2()
	rect.position = lerp(last_rect.position, target_rect.position, .5)
	rect.size = lerp(last_rect.size, target_rect.size, .5)
	
	var color = lerp(last_color, target_color, .5)
	var width = lerpf(last_width, target_width, .5)
	
	last_rect = rect
	last_color = color
	last_width = width
	draw_box(rect, color, width)
	$Center.position = rect.get_center()
	
	var radius = (rect.end-rect.get_center()).length()
	$Center/Options.radius = radius+45.
	
	if currently_hovered_component!=null:
		if not last_interactions == currently_hovered_component.get_interactions():
			
			for child in $Center/Options.get_children():
				child.queue_free()
			
			for interaction in currently_hovered_component.get_interactions():
				var label = Label.new()
				label.text = interaction.interaction_name
				$Center/Options.add_child(label)
	else:
		for child in $Center/Options.get_children():
			child.queue_free()
	


func draw_box(rect: Rect2, color: Color = Color.WHITE, width:float = 5) -> void:
	for side in [
		[Vector2(0,0), Vector2(1,0)],
		[Vector2(1,0), Vector2(1,1)],
		[Vector2(0,1), Vector2(0,0)],
		[Vector2(1,1), Vector2(0,1)],
	]:
		draw_line(rect.position+rect.size*side[0], rect.position+rect.size*side[1], color, width)
