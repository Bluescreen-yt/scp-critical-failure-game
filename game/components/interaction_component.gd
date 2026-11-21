@icon("res://dev_textures/interactable.png")
class_name InteractComponent
extends Area3D

## simple component for handling interactions

signal interacted(interaction: Interaction) ## emited when interacted

var interactions_cache := []
var local_aabb := AABB()

func _ready() -> void:
	recalculate_aabb()
	cache_interactons()
	
	child_order_changed.connect(recalculate_aabb)
	child_order_changed.connect(cache_interactons)

func cache_interactons() -> void:
	interactions_cache.clear()
	
	for child in get_children(): # scan for children that are interactable
		if not child is Interaction:
			continue
		
		interactions_cache.append(child)
	
	


## get list of interactions
func get_interactions() -> Array[Interaction]:
	return interactions_cache

## interact with interaction
func interact(interaction: Interaction) -> void:
	if not interaction in get_interactions(): # check if interaction is child of this object
		print_verbose("not interacting, interaction is not child [%s > %s]" % [interaction.name, interaction.interaction_name])
		return
	
	if interaction.interaction_disabled:
		print_verbose("not interacting, interaction dissabled [%s > %s]" % [interaction.name, interaction.interaction_name])
		return
	
	interaction.interact()
	interacted.emit(interaction)

func recalculate_aabb(): # to optimize re-calculations? idk it just makes the thing save aabb in memmory so pc doesn't have to calculate it every frame
	var final := AABB()
	
	for colision in get_children():
		if not colision is CollisionShape3D: # node is not colision
			continue
		if colision.shape==null: # check if colision has shape
			continue
		
		
		var shape : Shape3D = colision.shape # get shape of colision
		var shape_aabb : AABB = shape.get_debug_mesh().get_aabb() # get AABB thing
		shape_aabb = colision.transform * shape_aabb # local to Area3D
		final = final.merge(shape_aabb) # mergeeee
	
	local_aabb =final

## get's bounding box
func get_local_bounding_box() -> AABB:
	return local_aabb
