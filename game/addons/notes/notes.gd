@tool
extends EditorPlugin

var to_do_dock: EditorDock = null

func _enable_plugin() -> void:
	# Add autoloads here.
	pass


func _disable_plugin() -> void:
	# Remove autoloads here.
	pass


func _enter_tree() -> void:
	var to_do_panel : PackedScene= load("res://addons/notes/to_do_panel.tscn")
	
	if to_do_dock!=null: printerr("TO_DO_DOCK IS NOT NULL! please re-enable the addon!"); return
	
	to_do_dock = EditorDock.new()
	to_do_dock.add_child(to_do_panel.instantiate())
	to_do_dock.default_slot = EditorDock.DOCK_SLOT_RIGHT_BL
	
	add_dock(to_do_dock)
	

func _exit_tree() -> void:
	if to_do_dock!=null:
		remove_dock(to_do_dock)
		to_do_dock.queue_free()
		to_do_dock = null
	else:
		push_warning("TO_DO_DOCK was already null..")
