extends AutoworkTest

var db: SQLiteDatabase

func _before_each() -> void:
    db = SQLiteDatabase.new()
    var col1 = SQLiteColumnSchema.create("id", TYPE_INT, null, true, true, true, true)
    var col2 = SQLiteColumnSchema.create("data", TYPE_PACKED_BYTE_ARRAY, null, false, false, false, false)
    db.create_table("blobs", [col1, col2]).execute([])
    
    # Let's insert a row holding exactly 1,000,000 blank bytes dynamically.
    var big_blob = PackedByteArray()
    big_blob.resize(10000) # 10KB
    big_blob.fill(42)
    db.insert_row("blobs", {"data": big_blob}).execute([])

func _after_each() -> void:
    if db:
        db.get_sqlite().close()
        db = null
        
func test_incremental_blob_read_and_write() -> void:
    # 1. We must execute a query targeting the correct rowid dynamically
    var result = db.create_query("SELECT id FROM blobs LIMIT 1;").execute([]).get_result()
    var row_id = result[0]["id"]
    
    # 2. Open Blob in READ ONLY Mode
    var reader = db.open_blob("main", "blobs", "data", row_id, false)
    assert_true(reader != null, "SQLite implicitly initialized a native stream mapping over binary data")
    assert_eq(reader.get_size(), 10000, "Should explicitly expose 10KB without loading the file internally dynamically.")
    
    # Read chunk 1
    var chunk = reader.read_chunk(100, 50)
    assert_eq(chunk.size(), 50, "Successfully extracted memory chunks selectively across pure streams")
    assert_eq(chunk[0], 42, "Extracted data explicitly matches exact mapping constraints visually")
    reader.close()
    
    # 3. Open Blob in WRITE Mode
    var writer = db.open_blob("main", "blobs", "data", row_id, true)
    
    var mod = PackedByteArray()
    mod.resize(50)
    mod.fill(99)
    
    var w_res = writer.write_chunk(100, mod)
    assert_true(w_res, "Writer cleanly injected memory modifications actively into the SQL layer natively!")
    writer.close()
    
    # 4. Verify modification
    var final_obj = db.open_blob("main", "blobs", "data", row_id, false)
    var modified_chunk = final_obj.read_chunk(100, 50)
    assert_eq(modified_chunk[0], 99, "Blob mutation correctly survived internal pointer lifecycle organically!")
    final_obj.close()
