extends AutoworkTest

var db: SQLiteDatabase

func _before_each() -> void:
	db = SQLiteDatabase.new()

func _after_each() -> void:
	if db:
		db.close()
		db = null

func test_set_get_data_buffer() -> void:
	# Load a small DB from a raw PackedByteArray buffer to memory completely!
	# We first dump an in-memory DB out using backup, so we can read it into a buffer
	var dump_path = "user://temp_buffer_test.db"
	if FileAccess.file_exists(dump_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(dump_path))

	# Construct source DB
	var col1 = SQLiteColumnSchema.create("id", TYPE_INT, null, true, true, true, true)
	db.create_table("buffer_test", [col1]).execute([])
	db.insert_row("buffer_test", {"id": 1}).execute([])
	db.insert_row("buffer_test", {"id": 2}).execute([])
	db.backup_to(dump_path)

	# Read the bytes into a pure Godot script buffer
	var file = FileAccess.open(dump_path, FileAccess.READ)
	assert_not_null(file, "File must open")
	var buffer: PackedByteArray = file.get_buffer(file.get_length())
	file.close()

	assert_gt(buffer.size(), 0, "Buffer should have database raw pages")

	# Destroy connection explicitly and instantiate new memory
	db.close()
	db = SQLiteDatabase.new()
	db.resource_name = "buffered_raw_ram"
	
	# Pass buffer deeply into C API logic `sqlite3_deserialize` over VFS logic!
	db.set_data(buffer)
	
	# Verify
	var rows = db.select_rows("buffer_test", "").execute([]).get_result()
	assert_eq(rows.size(), 2, "Should retain 2 rows from raw memory byte injection")
	assert_eq(rows[0]["id"], 1)
	assert_eq(rows[1]["id"], 2)
