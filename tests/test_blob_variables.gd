extends AutoworkTest

var db: SQLiteDatabase

func _before_each() -> void:
	db = SQLiteDatabase.new()
	var col1 = SQLiteColumnSchema.create("id", TYPE_INT, null, true, true, true, true)
	var col2 = SQLiteColumnSchema.create("blob_data", TYPE_PACKED_BYTE_ARRAY, null, false, false, false, false)
	db.create_table("blobs", [col1, col2]).execute([])

func _after_each() -> void:
	if db:
		db.get_sqlite().close()
		db = null

func test_packed_byte_array_blob() -> void:
	var bytes = PackedByteArray([0x00, 0xFF, 0x1A, 0x2B, 0x3C])
	
	db.insert_row("blobs", {"blob_data": bytes}).execute([])
	
	var r = db.select_rows("blobs", "").execute([]).get_result()
	assert_eq(r.size(), 1)
	
	var fetched_bytes: PackedByteArray = r[0].blob_data
	assert_eq(fetched_bytes.size(), 5)
	assert_eq(fetched_bytes[1], 0xFF)
	assert_eq(fetched_bytes[4], 0x3C)
