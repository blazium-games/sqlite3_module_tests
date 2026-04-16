extends AutoworkTest

var db: SQLiteDatabase

func _before_each() -> void:
	db = SQLiteDatabase.new()

func _after_each() -> void:
	if db:
		db.get_sqlite().close()
		db = null

func test_serialize_object() -> void:
	# Build an object
	var node = Node3D.new()
	node.scale = Vector3(2, 2, 2)
	node.position = Vector3(10, 25.5, 90)
	
	# Serialize
	var res = db.serialize_object("save_data", "hero_slot_1", node)
	assert_true(res, "Object should serialize cleanly")
	
	# Deserialize
	var empty_node = Node3D.new()
	var d_res = db.deserialize_object("save_data", "hero_slot_1", empty_node)
	assert_true(d_res, "Object should deserialize cleanly")
	
	assert_eq(empty_node.scale, Vector3(2, 2, 2))
	assert_eq(empty_node.position, Vector3(10, 25.5, 90))
	
	node.free()
	empty_node.free()

func test_instantiate_object() -> void:
	var mesh = MeshInstance3D.new()
	mesh.scale = Vector3(5, 5, 5)
	mesh.position = Vector3(-100, -200, -300)
	mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	
	var res = db.serialize_object("save_data", "level_1", mesh)
	assert_true(res, "Mesh should serialize cleanly")
	
	var inst = db.instantiate_object("save_data", "level_1")
	assert_not_null(inst, "Should successfully instantate object")
	assert_eq(inst.get_class(), "MeshInstance3D")
	assert_eq(inst.scale, Vector3(5, 5, 5))
	assert_eq(inst.position, Vector3(-100, -200, -300))
	assert_eq(inst.cast_shadow, GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)

	mesh.free()
	inst.free()
