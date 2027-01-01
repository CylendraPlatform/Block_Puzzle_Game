class_name CampaignCatalog
extends RefCounted
## Campaigns with stable level ids (M1.3-B; docs/architecture/M1_3_UNIFIED_GAMEPLAY_PLAN.md).
## Read-only: no save access and no routing. Not wired to gameplay yet.
##
## Classic = the 100 legacy levels, in exactly the order Catalog uses for the legacy save
## index, with ids "legacy-<file id>" (the ids V1Adapter and ProgressStore.classic_id use).
## Chapter 1 = the positioned-gate chapter (design/chapter1/CHAPTER1_DESIGN.md). Levels 01-05 are
## built so far; they play on the dev-only route with an isolated store (GameLaunch).

const CLASSIC := "classic"
const COMMERCIAL := "campaign"
const CHAPTER1 := "chapter1"
const ADVANCED_QA := "advanced_qa"
const CHALLENGE_QA := "challenge_qa"
const DEPTH_PILOT := "depth_pilot"
const ALPHA30_PREVIEW := "alpha30_preview"
## GP-1 prototype levels A, B and C (dev route only; isolated progress store). Never part of
## Classic, Chapter 1 or the level select.
const GATE_PROTO := "gate_proto"
const GATE_PROTO_DIR := "res://levels_v2/gate_proto/"
const GATE_PROTO_FILES := ["proto_a.json", "proto_b.json", "proto_c.json"]
const CHAPTER1_DIR := "res://levels_v2/chapter1/"
const CHAPTER1_FILES := ["ch1_01.json", "ch1_02.json", "ch1_03.json", "ch1_04.json", "ch1_05.json"]
const ADVANCED_QA_DIR := "res://levels_v2/benchmark_advanced/"
const ADVANCED_QA_FILES := ["adv_001.json", "adv_002.json", "adv_003.json"]
const DEPTH_PILOT_DIR := "res://levels_v2/depth_pilot/"
const DEPTH_PILOT_FILES := ["dp_01.json", "dp_02.json", "dp_03.json"]
const ALPHA30_DIR := "res://levels_v2/alpha30/"
const PT07_DIR := "res://levels_v2/pt07/"
const PT08_DIR := "res://levels_v2/pt08/"
const PT15A_DIR := "res://levels_v2/pt15a/"
const PT15C_DIR := "res://levels_v2/pt15c/"
const PT15D_DIR := "res://levels_v2/pt15d/"
const PT15E_DIR := "res://levels_v2/pt15e/"
const PT15F_DIR := "res://levels_v2/pt15f/"
const PT15G_DIR := "res://levels_v2/pt15g/"
const PT15H_DIR := "res://levels_v2/pt15h/"
const PT15I_DIR := "res://levels_v2/pt15i/"
const PT15J_DIR := "res://levels_v2/pt15j/"
const PT15K_DIR := "res://levels_v2/pt15k/"

## {"levels": [{id, campaign, order, path, par, legacy_id}], "diagnostics": PackedStringArray}.
## Any diagnostic means the stable-id mapping cannot be trusted (unreadable file, duplicate id,
## missing par, or a file id that no longer equals its save index + 1).
static func build(campaign: String) -> Dictionary:
	if campaign == CLASSIC:
		return _build_classic()
	if campaign == CHAPTER1:
		return _build_v2_list(CHAPTER1, CHAPTER1_DIR, CHAPTER1_FILES, func(order: int, name: String) -> String:
			return "Chapter 1 — %02d %s" % [order + 1, name])
	if campaign == GATE_PROTO:
		return _build_v2_list(GATE_PROTO, GATE_PROTO_DIR, GATE_PROTO_FILES, func(order: int, name: String) -> String:
			return "Prototype %s — %s" % [String.chr(65 + order), name])
	if campaign == ADVANCED_QA:
		return _build_v2_list(ADVANCED_QA, ADVANCED_QA_DIR, ADVANCED_QA_FILES, func(order: int, name: String) -> String:
			return "Advanced QA %02d — %s" % [order + 1, name])
	if campaign == CHALLENGE_QA:
		return _build_v2_list(CHALLENGE_QA, CHAPTER1_DIR, CHAPTER1_FILES, func(order: int, name: String) -> String:
			return "Challenge QA %02d — %s" % [order + 1, name])
	if campaign == DEPTH_PILOT:
		return _build_v2_list(DEPTH_PILOT, DEPTH_PILOT_DIR, DEPTH_PILOT_FILES, func(_order: int, name: String) -> String:
			return name)
	if campaign == ALPHA30_PREVIEW:
		var afiles: Array = []
		for i in range(1, 31):
			afiles.append("a%02d.json" % i)
		return _build_v2_list(ALPHA30_PREVIEW, ALPHA30_DIR, afiles, func(order: int, name: String) -> String:
			return "Alpha %02d — %s" % [order + 1, name])
	if campaign == COMMERCIAL:
		var comm := build_commercial()
		return {"levels": comm["levels"], "diagnostics": comm["diagnostics"]}
	return {"levels": [], "diagnostics": PackedStringArray(["unknown campaign '%s'" % campaign])}

const MAX_PAR := 1000000

static func is_positive_whole(v: Variant) -> bool:
	if typeof(v) == TYPE_INT:
		var iv := int(v)
		return iv >= 1 and iv <= MAX_PAR
	if typeof(v) == TYPE_FLOAT:
		var fv := float(v)
		return is_finite(fv) and fv >= 1.0 and fv <= float(MAX_PAR) and fv == floor(fv)
	return false

static func _is_nonneg_whole(v: Variant, cap: int) -> bool:
	if typeof(v) == TYPE_INT:
		var iv := int(v)
		return iv >= 0 and iv <= cap
	if typeof(v) == TYPE_FLOAT:
		var fv := float(v)
		return is_finite(fv) and fv >= 0.0 and fv <= float(cap) and fv == floor(fv)
	return false

## Validated challenge metadata contract (PT02-F01, FD-02).
static func validate_challenge_cfg(raw: Variant) -> Dictionary:
	var diags := PackedStringArray()
	if raw == null:
		return {"ok": true, "config": {}, "diagnostics": diags}
	if not (raw is Dictionary):
		diags.append("challenge must be a Dictionary")
		return {"ok": false, "config": {}, "diagnostics": diags}
	var d: Dictionary = raw
	if d.is_empty():
		return {"ok": true, "config": {}, "diagnostics": diags}
	var t_val: Variant = d.get("time_limit_sec", 0)
	if not _is_nonneg_whole(t_val, 3600):
		diags.append("challenge.time_limit_sec must be an integer 0..3600")
	var m_val: Variant = d.get("move_budget", 0)
	if not _is_nonneg_whole(m_val, 10000):
		diags.append("challenge.move_budget must be an integer 0..10000")
	var hf_val: Variant = d.get("hard_fail", false)
	if typeof(hf_val) != TYPE_BOOL:
		diags.append("challenge.hard_fail must be a bool")
	var mand_val: Variant = d.get("mandatory", true)
	if typeof(mand_val) != TYPE_BOOL:
		diags.append("challenge.mandatory must be a bool")
	if bool(hf_val) and bool(mand_val):
		diags.append("FD-02: mandatory level cannot set challenge.hard_fail=true")
	if not diags.is_empty():
		return {"ok": false, "config": {}, "diagnostics": diags}
	return {
		"ok": true,
		"config": {
			"time_limit_sec": int(t_val),
			"move_budget": int(m_val),
			"hard_fail": bool(hf_val),
			"mandatory": bool(mand_val),
		},
		"diagnostics": diags,
	}

## Strict commercial campaign catalog (R3-IR-004, R301-F03). Any diagnostic sets ok=false and blocks launch.
static func build_commercial(chapters_override: Variant = null) -> Dictionary:
	var diags := PackedStringArray()
	if chapters_override != null and not (chapters_override is Array):
		diags.append("chapters_override must be an Array")
		return {"ok": false, "chapters": [], "levels": [], "diagnostics": diags}
	var chapters_spec: Array = chapters_override if chapters_override is Array else _default_commercial_chapters()
	if chapters_spec.is_empty():
		diags.append("commercial catalog has no chapters")
		return {"ok": false, "chapters": [], "levels": [], "diagnostics": diags}
	var seen_chapters := {}
	var seen_levels := {}
	var out_chapters: Array = []
	var out_levels: Array = []
	var global_order := 0
	for expected_order in chapters_spec.size():
		var ch_raw: Variant = chapters_spec[expected_order]
		if not (ch_raw is Dictionary):
			diags.append("chapter %d is not a Dictionary" % expected_order)
			continue
		var ch: Dictionary = ch_raw
		if typeof(ch.get("id", null)) != TYPE_STRING or str(ch["id"]).is_empty():
			diags.append("chapter %d: missing or non-string id" % expected_order)
			continue
		var ch_id := str(ch["id"])
		if seen_chapters.has(ch_id):
			diags.append("duplicate chapter id '%s'" % ch_id)
			continue
		seen_chapters[ch_id] = true
		if typeof(ch.get("order", null)) != TYPE_INT or int(ch["order"]) != expected_order:
			diags.append("chapter '%s': order must be %d" % [ch_id, expected_order])
		if typeof(ch.get("title", null)) != TYPE_STRING or str(ch["title"]).is_empty():
			diags.append("chapter '%s': missing or non-string title" % ch_id)
		var ch_levels_raw: Variant = ch.get("levels", null)
		if not (ch_levels_raw is Array) or (ch_levels_raw as Array).is_empty():
			diags.append("chapter '%s': levels must be a non-empty Array" % ch_id)
			continue
		var ch_levels: Array = []
		var mandatory_count := 0
		for lv_raw in (ch_levels_raw as Array):
			if not (lv_raw is Dictionary):
				diags.append("chapter '%s': level entry is not a Dictionary" % ch_id)
				continue
			var lv: Dictionary = lv_raw
			if typeof(lv.get("id", null)) != TYPE_STRING or str(lv["id"]).is_empty():
				diags.append("chapter '%s': level missing string id" % ch_id)
				continue
			var lid := str(lv["id"])
			if seen_levels.has(lid):
				diags.append("duplicate level id '%s'" % lid)
				continue
			seen_levels[lid] = true
			if typeof(lv.get("path", null)) != TYPE_STRING:
				diags.append("level '%s': path must be a String" % lid)
				continue
			var lpath := str(lv["path"])
			if lpath.contains("..") or lpath.simplify_path() != lpath or not lpath.begins_with("res://levels_v2/"):
				diags.append("level '%s': disallowed or unnormalized path '%s'" % [lid, lpath])
				continue
			if not FileAccess.file_exists(lpath):
				diags.append("level '%s': file not found '%s'" % [lid, lpath])
				continue
			var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(lpath))
			if not (parsed is Dictionary):
				diags.append("level '%s': invalid JSON at '%s'" % [lid, lpath])
				continue
			var def: Dictionary = parsed
			if str(def.get("id", "")) != lid:
				diags.append("level '%s': manifest id does not match JSON id '%s'" % [lid, str(def.get("id", ""))])
				continue
			var vdiags := LevelValidator.validate_v2(def)
			if not vdiags.is_empty():
				diags.append("level '%s': failed v2 validation (%s)" % [lid, vdiags[0]])
				continue
			var raw_par: Variant = def.get("authored_metrics", {}).get("par", null)
			if not is_positive_whole(raw_par):
				diags.append("level '%s': authored_metrics.par must be a positive whole number" % lid)
				continue
			var par := int(raw_par)
			var mandatory := true
			if lv.has("mandatory"):
				if typeof(lv["mandatory"]) != TYPE_BOOL:
					diags.append("level '%s': mandatory must be bool" % lid)
					continue
				mandatory = bool(lv["mandatory"])
			if mandatory:
				mandatory_count += 1
			var challenge_cfg := {}
			if lv.has("challenge"):
				var cval := validate_challenge_cfg(lv["challenge"])
				if not bool(cval.get("ok", false)):
					diags.append("level '%s': invalid challenge (%s)" % [lid, str(cval.get("diagnostics", []))])
					continue
				challenge_cfg = cval["config"]
			var entry := {
				"id": lid,
				"campaign": COMMERCIAL,
				"chapter_id": ch_id,
				"order": global_order,
				"path": lpath,
				"par": par,
				"mandatory": mandatory,
				"legacy_id": 0,
				"title": "%s — %s" % [str(ch.get("title", ch_id)), str(def.get("name", lid))],
			}
			if not challenge_cfg.is_empty():
				entry["challenge"] = challenge_cfg
			ch_levels.append(entry)
			out_levels.append(entry)
			global_order += 1
		if mandatory_count == 0:
			diags.append("chapter '%s': must contain at least one mandatory level" % ch_id)
		out_chapters.append({
			"id": ch_id,
			"order": expected_order,
			"title": str(ch.get("title", ch_id)),
			"levels": ch_levels,
		})
	var ok := diags.is_empty()
	return {
		"ok": ok,
		"chapters": out_chapters if ok else [],
		"levels": out_levels if ok else [],
		"diagnostics": diags,
	}

static func _default_commercial_chapters() -> Array:
	var challenge_by_num := {
		10: {"time_limit_sec": 90, "hard_fail": false, "mandatory": true},
		19: {"move_budget": 14, "hard_fail": false, "mandatory": true},
		20: {"time_limit_sec": 120, "hard_fail": false, "mandatory": true},
		30: {"time_limit_sec": 150, "move_budget": 42, "hard_fail": false, "mandatory": true},
	}
	var worlds := [
		{"id": "ch-01", "order": 0, "title": "World 1 — Sunlit Workshop", "start": 1, "end": 10},
		{"id": "ch-02", "order": 1, "title": "World 2 — Coastal Harbor", "start": 11, "end": 20},
		{"id": "ch-03", "order": 2, "title": "World 3 — Twilight Observatory", "start": 21, "end": 30},
	]
	var out: Array = []
	for w in worlds:
		var lvls: Array = []
		for n in range(int(w["start"]), int(w["end"]) + 1):
			var lv := {
				"id": "a%02d" % n,
				"path": ALPHA30_DIR + ("a%02d.json" % n),
				"mandatory": true,
			}
			if challenge_by_num.has(n):
				lv["challenge"] = challenge_by_num[n]
			lvls.append(lv)
		out.append({
			"id": str(w["id"]),
			"order": int(w["order"]),
			"title": str(w["title"]),
			"levels": lvls,
		})
	if bool(ProjectSettings.get_setting("gameplay/pt08_campaign_enabled", false)) or OS.has_feature("pt14a_review") or OS.has_feature("pt15a_pilot") or OS.has_feature("pt15c_review") or OS.has_feature("pt15d_review") or OS.has_feature("pt15e_review") or OS.has_feature("pt15f_review") or OS.has_feature("pt15g_review") or OS.has_feature("pt15h_review") or OS.has_feature("pt15i_review") or OS.has_feature("pt15j_review") or OS.has_feature("pt15k_review"):
		var pt08_worlds := [
			{"id": "ch-04-bottlenecks", "order": out.size(), "title": "World 4 — Bottleneck Mastery (31–40)", "nums": range(31, 41)},
			{"id": "ch-05-interdependent", "order": out.size() + 1, "title": "World 5 — Interdependent Reasoning (41–50)", "nums": range(41, 51)},
			{"id": "ch-06-mastery", "order": out.size() + 2, "title": "World 6 — Multi-Step Mastery (51–60)", "nums": range(51, 61)},
		]
		var pt08_challenges := {
			33: {"move_budget": 56, "hard_fail": false, "mandatory": true},
			40: {"move_budget": 52, "hard_fail": false, "mandatory": true},
			50: {"move_budget": 64, "hard_fail": false, "mandatory": true},
			60: {"move_budget": 72, "hard_fail": false, "mandatory": true},
		}
		for pw in pt08_worlds:
			var w_lvls: Array = []
			for n in (pw["nums"] as Array):
				var base_dir := PT07_DIR if n <= 33 else PT08_DIR
				var lv := {
					"id": "a%02d" % n,
					"path": base_dir + ("a%02d.json" % n),
					"mandatory": true,
				}
				if pt08_challenges.has(n):
					lv["challenge"] = pt08_challenges[n]
				w_lvls.append(lv)
			out.append({
				"id": str(pw["id"]),
				"order": int(pw["order"]),
				"title": str(pw["title"]),
				"levels": w_lvls,
			})
		if bool(ProjectSettings.get_setting("gameplay/pt15a_pilot_enabled", false)) or OS.has_feature("pt15a_pilot") or OS.has_feature("pt15c_review") or OS.has_feature("pt15d_review") or OS.has_feature("pt15e_review") or OS.has_feature("pt15f_review") or OS.has_feature("pt15g_review") or OS.has_feature("pt15h_review") or OS.has_feature("pt15i_review") or OS.has_feature("pt15j_review") or OS.has_feature("pt15k_review"):
			var pt15a_lvls: Array = []
			for n in range(61, 66):
				var lv := {
					"id": "a%02d" % n,
					"path": PT15A_DIR + ("a%02d.json" % n),
					"mandatory": true,
				}
				if n == 65:
					lv["challenge"] = {"move_budget": 76, "hard_fail": false, "mandatory": true}
				pt15a_lvls.append(lv)
			out.append({
				"id": "ch-07-advanced-pilot",
				"order": out.size(),
				"title": "World 7 — Advanced Pilot (61–65)",
				"levels": pt15a_lvls,
			})
			if bool(ProjectSettings.get_setting("gameplay/pt15c_review_enabled", false)) or OS.has_feature("pt15c_review") or OS.has_feature("pt15d_review") or OS.has_feature("pt15e_review") or OS.has_feature("pt15f_review") or OS.has_feature("pt15g_review") or OS.has_feature("pt15h_review") or OS.has_feature("pt15i_review") or OS.has_feature("pt15j_review") or OS.has_feature("pt15k_review"):
				var pt15c_lvls: Array = []
				for n in range(66, 71):
					var lv := {
						"id": "a%02d" % n,
						"path": PT15C_DIR + ("a%02d.json" % n),
						"mandatory": true,
					}
					pt15c_lvls.append(lv)
				out.append({
					"id": "ch-08-sequential-gates",
					"order": out.size(),
					"title": "World 8 — Sequential Gates (66–70)",
					"levels": pt15c_lvls,
				})
				if bool(ProjectSettings.get_setting("gameplay/pt15d_review_enabled", false)) or OS.has_feature("pt15d_review") or OS.has_feature("pt15e_review") or OS.has_feature("pt15f_review") or OS.has_feature("pt15g_review") or OS.has_feature("pt15h_review") or OS.has_feature("pt15i_review") or OS.has_feature("pt15j_review") or OS.has_feature("pt15k_review"):
					var pt15d_lvls: Array = []
					for n in range(71, 76):
						pt15d_lvls.append({
							"id": "a%02d" % n,
							"path": PT15D_DIR + ("a%02d.json" % n),
							"mandatory": true,
						})
					out.append({
						"id": "ch-09-sequential-complexity",
						"order": out.size(),
						"title": "World 9 — Complexity Pilot (71–75)",
						"levels": pt15d_lvls,
					})
					if bool(ProjectSettings.get_setting("gameplay/pt15e_review_enabled", false)) or OS.has_feature("pt15e_review") or OS.has_feature("pt15f_review") or OS.has_feature("pt15g_review") or OS.has_feature("pt15h_review") or OS.has_feature("pt15i_review") or OS.has_feature("pt15j_review") or OS.has_feature("pt15k_review"):
						var pt15e_lvls: Array = []
						for n in range(76, 81):
							pt15e_lvls.append({
								"id": "a%02d" % n,
								"path": PT15E_DIR + ("a%02d.json" % n),
								"mandatory": true,
							})
						out.append({
							"id": "ch-10-spawners-axis-lock",
							"order": out.size(),
							"title": "World 10 — Spawners & Axis Lock (76–80)",
							"levels": pt15e_lvls,
						})
						if bool(ProjectSettings.get_setting("gameplay/pt15f_review_enabled", false)) or OS.has_feature("pt15f_review") or OS.has_feature("pt15g_review") or OS.has_feature("pt15h_review") or OS.has_feature("pt15i_review") or OS.has_feature("pt15j_review") or OS.has_feature("pt15k_review"):
							var pt15f_lvls: Array = []
							for n in range(81, 86):
								pt15f_lvls.append({
									"id": "a%02d" % n,
									"path": PT15F_DIR + ("a%02d.json" % n),
									"mandatory": true,
								})
							out.append({
								"id": "ch-11-advanced-mechanics",
								"order": out.size(),
								"title": "World 11 — Advanced Mechanics (81–85)",
								"levels": pt15f_lvls,
							})
							if bool(ProjectSettings.get_setting("gameplay/pt15g_review_enabled", false)) or OS.has_feature("pt15g_review") or OS.has_feature("pt15h_review") or OS.has_feature("pt15i_review") or OS.has_feature("pt15j_review") or OS.has_feature("pt15k_review"):
								var pt15g_lvls: Array = []
								for n in range(86, 91):
									pt15g_lvls.append({
										"id": "a%02d" % n,
										"path": PT15G_DIR + ("a%02d.json" % n),
										"mandatory": true,
									})
								out.append({
									"id": "ch-12-mastery-gauntlet",
									"order": out.size(),
									"title": "World 12 — Mastery Gauntlet (86–90)",
									"levels": pt15g_lvls,
								})
								if bool(ProjectSettings.get_setting("gameplay/pt15h_review_enabled", false)) or OS.has_feature("pt15h_review") or OS.has_feature("pt15i_review") or OS.has_feature("pt15j_review") or OS.has_feature("pt15k_review"):
									var pt15h_lvls: Array = []
									for n in range(91, 96):
										pt15h_lvls.append({
											"id": "a%02d" % n,
											"path": PT15H_DIR + ("a%02d.json" % n),
											"mandatory": true,
										})
									out.append({
										"id": "ch-13-apex-gauntlet",
										"order": out.size(),
										"title": "World 13 — Apex Gauntlet (91–95)",
										"levels": pt15h_lvls,
									})
									if bool(ProjectSettings.get_setting("gameplay/pt15i_review_enabled", false)) or OS.has_feature("pt15i_review") or OS.has_feature("pt15j_review") or OS.has_feature("pt15k_review"):
										var pt15i_lvls: Array = []
										for n in range(96, 101):
											pt15i_lvls.append({
												"id": "a%02d" % n,
												"path": PT15I_DIR + ("a%02d.json" % n),
												"mandatory": true,
											})
										out.append({
											"id": "ch-14-grand-apex",
											"order": out.size(),
											"title": "World 14 — Grand Apex (96–100)",
											"levels": pt15i_lvls,
										})
										if bool(ProjectSettings.get_setting("gameplay/pt15j_review_enabled", false)) or OS.has_feature("pt15j_review") or OS.has_feature("pt15k_review"):
											var pt15j_lvls: Array = []
											for n in range(101, 106):
												pt15j_lvls.append({
													"id": "a%02d" % n,
													"path": PT15J_DIR + ("a%02d.json" % n),
													"mandatory": true,
												})
											out.append({
												"id": "ch-15-obsidian-vault",
												"order": out.size(),
												"title": "World 15 — Obsidian Vault (101–105)",
												"levels": pt15j_lvls,
											})
											if bool(ProjectSettings.get_setting("gameplay/pt15k_review_enabled", false)) or OS.has_feature("pt15k_review"):
												var pt15k_lvls: Array = []
												for n in range(106, 111):
													pt15k_lvls.append({
														"id": "a%02d" % n,
														"path": PT15K_DIR + ("a%02d.json" % n),
														"mandatory": true,
													})
												out.append({
													"id": "ch-16-prism-sanctum",
													"order": out.size(),
													"title": "World 16 — Prism Sanctum (106–110)",
													"levels": pt15k_lvls,
												})
	elif bool(ProjectSettings.get_setting("gameplay/pt07_proto_enabled", false)):
		var pt07_lvls: Array = []
		for n in [31, 32, 33]:
			var lv := {
				"id": "a%02d" % n,
				"path": PT07_DIR + ("a%02d.json" % n),
				"mandatory": true,
			}
			if n == 33:
				lv["challenge"] = {"move_budget": 56, "hard_fail": false, "mandatory": true}
			pt07_lvls.append(lv)
		out.append({
			"id": "ch-04-pt07",
			"order": out.size(),
			"title": "World 4 — PT-07 Prototype (31–33)",
			"levels": pt07_lvls,
		})
	return out

static func levels(campaign: String) -> Array:
	return build(campaign)["levels"]

## The entry for `id`, or {} when the campaign has no such level.
static func find(campaign: String, id: String) -> Dictionary:
	for entry in levels(campaign):
		if str(entry["id"]) == id:
			return entry
	return {}

static func _build_classic() -> Dictionary:
	var out: Array = []
	var diags := PackedStringArray()
	var seen := {}
	var paths := Catalog.list_paths()
	for order in paths.size():
		var path: String = paths[order]
		var json := JSON.new()
		if json.parse(FileAccess.get_file_as_string(path)) != OK or not json.data is Dictionary or not json.data.has("id"):
			diags.append("%s: unreadable or has no id" % path.get_file())
			continue
		var raw: Dictionary = json.data
		var legacy_id := int(raw["id"])
		var id := "legacy-%d" % legacy_id
		if seen.has(id):
			diags.append("%s: duplicate id %s" % [path.get_file(), id])
		seen[id] = true
		if id != ProgressStore.classic_id(order):
			diags.append("%s: id %s does not match save index %d" % [path.get_file(), id, order])
		var par := int(raw.get("par", 0))
		if par <= 0:
			diags.append("%s: missing par" % path.get_file())
		out.append({"id": id, "campaign": CLASSIC, "order": order, "path": path, "par": par, "legacy_id": legacy_id})
	return {"levels": out, "diagnostics": diags}

## Schema-v2 campaigns listed by file. Entries carry a "title" ("Prototype A — First Door",
## "Chapter 1 — 01 First Door") instead of a legacy number.
static func _build_v2_list(campaign: String, dir: String, files: Array, title: Callable) -> Dictionary:
	var out: Array = []
	var diags := PackedStringArray()
	for order in files.size():
		var path: String = dir + str(files[order])
		var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		if not raw is Dictionary or not raw.has("id"):
			diags.append("%s: unreadable or has no id" % path.get_file())
			continue
		var par := int(raw.get("authored_metrics", {}).get("par", 0))
		if par <= 0:
			diags.append("%s: missing par" % path.get_file())
		out.append({"id": str(raw["id"]), "campaign": campaign, "order": order, "path": path, "par": par, "legacy_id": 0,
			"title": title.call(order, str(raw.get("name", "")))})
	return {"levels": out, "diagnostics": diags}
