extends SceneTree
## R3-01 Commercial Campaign Catalog strict validation tests (R3-IR-004).
##   godot --headless --path . --script res://test/test_campaign_catalog.gd

var _fails := 0

func _ok(cond: bool, msg: String) -> void:
	if cond:
		print("  PASS  ", msg)
	else:
		print("  FAIL  ", msg)
		_fails += 1

func _initialize() -> void:
	print("== test_campaign_catalog ==")
	_default_commercial_catalog()
	_rejects_invalid_catalogs()
	_preserves_existing_catalogs()
	print("== done: %d failure(s) ==" % _fails)
	quit(1 if _fails > 0 else 0)

func _default_commercial_catalog() -> void:
	_ok(CampaignCatalog.COMMERCIAL == "campaign", "CampaignCatalog.COMMERCIAL == 'campaign'")
	var res := CampaignCatalog.build_commercial()
	_ok(bool(res.get("ok", false)), "default commercial catalog is ok")
	_ok((res.get("diagnostics", PackedStringArray()) as PackedStringArray).is_empty(), "default commercial catalog has 0 diagnostics")
	var chapters: Array = res.get("chapters", [])
	var levels: Array = res.get("levels", [])
	_ok(chapters.size() == 3, "default commercial catalog exposes 3 chapters (Vertical Slice)")
	_ok(levels.size() == 14, "default commercial catalog exposes 14 Vertical Slice levels")
	for i in 6:
		var lv: Dictionary = levels[i]
		_ok(str(lv.get("id", "")) == "ch1-%02d" % (i + 1), "level %d stable id is ch1-%02d" % [i, i + 1])
		_ok(bool(lv.get("mandatory", false)), "level %d is mandatory" % i)
		_ok(int(lv.get("par", 0)) > 0, "level %d has positive par" % i)

func _rejects_invalid_catalogs() -> void:
	var valid_lv := {"id": "ch1-01", "path": "res://levels_v2/chapter1/ch1_01.json", "mandatory": true}
	var valid_lv2 := {"id": "ch1-02", "path": "res://levels_v2/chapter1/ch1_02.json", "mandatory": true}

	# 1. Empty chapters
	var r1 := CampaignCatalog.build_commercial([])
	_ok(not bool(r1.get("ok", true)) and not (r1.get("diagnostics", PackedStringArray()) as PackedStringArray).is_empty(), "rejects empty chapter list")

	# 2. Duplicate chapter IDs
	var r2 := CampaignCatalog.build_commercial([
		{"id": "ch-01", "order": 0, "title": "A", "levels": [valid_lv]},
		{"id": "ch-01", "order": 1, "title": "B", "levels": [valid_lv2]},
	])
	_ok(not bool(r2.get("ok", true)), "rejects duplicate chapter IDs")

	# 3. Non-contiguous chapter order
	var r3 := CampaignCatalog.build_commercial([
		{"id": "ch-01", "order": 0, "title": "A", "levels": [valid_lv]},
		{"id": "ch-02", "order": 2, "title": "B", "levels": [valid_lv2]},
	])
	_ok(not bool(r3.get("ok", true)), "rejects non-contiguous chapter ordering")

	# 4. No mandatory levels in a chapter
	var r4 := CampaignCatalog.build_commercial([
		{"id": "ch-01", "order": 0, "title": "A", "levels": [{"id": "ch1-01", "path": "res://levels_v2/chapter1/ch1_01.json", "mandatory": false}]},
	])
	_ok(not bool(r4.get("ok", true)), "rejects chapter with zero mandatory levels")

	# 5. Disallowed resource path (outside res://levels_v2/ or Classic levels/)
	var r5 := CampaignCatalog.build_commercial([
		{"id": "ch-01", "order": 0, "title": "A", "levels": [{"id": "legacy-1", "path": "res://levels/level_001.json", "mandatory": true}]},
	])
	_ok(not bool(r5.get("ok", true)), "rejects disallowed Classic path in commercial catalog")

	# 6. Missing level file
	var r6 := CampaignCatalog.build_commercial([
		{"id": "ch-01", "order": 0, "title": "A", "levels": [{"id": "ch1-99", "path": "res://levels_v2/chapter1/missing_99.json", "mandatory": true}]},
	])
	_ok(not bool(r6.get("ok", true)), "rejects missing level file")

	# 7. Manifest ID != JSON ID
	var r7 := CampaignCatalog.build_commercial([
		{"id": "ch-01", "order": 0, "title": "A", "levels": [{"id": "wrong-id", "path": "res://levels_v2/chapter1/ch1_01.json", "mandatory": true}]},
	])
	_ok(not bool(r7.get("ok", true)), "rejects manifest ID != JSON ID")

	# 8. Duplicate level ID across chapters
	var r8 := CampaignCatalog.build_commercial([
		{"id": "ch-01", "order": 0, "title": "A", "levels": [valid_lv]},
		{"id": "ch-02", "order": 1, "title": "B", "levels": [valid_lv]},
	])
	_ok(not bool(r8.get("ok", true)), "rejects duplicate level ID across chapters")

	# 9. Invalid field types
	var r9 := CampaignCatalog.build_commercial([
		{"id": 123, "order": "0", "title": "A", "levels": [valid_lv]},
	])
	_ok(not bool(r9.get("ok", true)), "rejects invalid field types")

	# 10. R301-F03: non-null chapters_override of wrong type must fail (never fall back to default)
	for bad_override in ["not_an_array", 42, {"id": "ch-01"}]:
		var r10 := CampaignCatalog.build_commercial(bad_override)
		_ok(not bool(r10.get("ok", true)), "rejects non-Array chapters_override (%s)" % str(typeof(bad_override)))
		_ok((r10.get("chapters", []) as Array).is_empty() and (r10.get("levels", []) as Array).is_empty(), "wrong-type chapters_override returns empty chapters/levels")

	# 11. R301-F03: path traversal rejected
	var r11 := CampaignCatalog.build_commercial([
		{"id": "ch-01", "order": 0, "title": "A", "levels": [{"id": "proto-a", "path": "res://levels_v2/chapter1/../gate_proto/proto_a.json", "mandatory": true}]},
	])
	_ok(not bool(r11.get("ok", true)), "rejects path traversal with .. in resource path")

	# 12. R301-F03 & R301-RV1-F03: par must be a finite positive whole number in supported range
	_ok(CampaignCatalog.is_positive_whole(1), "par=1 is valid positive whole")
	_ok(CampaignCatalog.is_positive_whole(3), "par=3 is valid positive whole")
	_ok(CampaignCatalog.is_positive_whole(3.0), "par=3.0 (JSON float whole) is valid positive whole")
	_ok(CampaignCatalog.is_positive_whole(1000000), "par=1000000 upper bound valid")
	_ok(not CampaignCatalog.is_positive_whole(1000001), "par=1000001 above bound rejected")
	_ok(not CampaignCatalog.is_positive_whole(2.000001), "par=2.000001 (approx-equal trap) rejected")
	_ok(not CampaignCatalog.is_positive_whole(2.999999), "par=2.999999 (approx-equal trap) rejected")
	_ok(not CampaignCatalog.is_positive_whole(INF), "par=INF rejected")
	_ok(not CampaignCatalog.is_positive_whole(NAN), "par=NAN rejected")
	_ok(not CampaignCatalog.is_positive_whole(2.5), "par=2.5 (fractional) rejected")
	_ok(not CampaignCatalog.is_positive_whole(0), "par=0 rejected")
	_ok(not CampaignCatalog.is_positive_whole(-1), "par=-1 rejected")
	_ok(not CampaignCatalog.is_positive_whole("3"), "par='3' (string) rejected")
	_ok(not CampaignCatalog.is_positive_whole(true), "par=true (bool) rejected")

func _preserves_existing_catalogs() -> void:
	var c := CampaignCatalog.build(CampaignCatalog.CLASSIC)
	_ok(c["levels"].size() == 100 and (c["diagnostics"] as PackedStringArray).is_empty(), "Classic catalog unchanged (100 levels, 0 diagnostics)")
	var ch1 := CampaignCatalog.build(CampaignCatalog.CHAPTER1)
	_ok(ch1["levels"].size() == 5 and (ch1["diagnostics"] as PackedStringArray).is_empty(), "Dev Chapter 1 catalog unchanged (5 levels, 0 diagnostics)")
	var gp := CampaignCatalog.build(CampaignCatalog.GATE_PROTO)
	_ok(gp["levels"].size() == 3 and (gp["diagnostics"] as PackedStringArray).is_empty(), "Gate Prototype catalog unchanged (3 levels, 0 diagnostics)")
