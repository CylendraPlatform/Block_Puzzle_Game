class_name CampaignProgress
extends RefCounted
## Pure, deterministic commercial campaign progression & resume policy (R3-IR-001).
## Operates over ProgressStore + validated CampaignCatalog chapter definitions.
## Never clamps unknown/locked identifiers and never blocks mandatory progression on optional levels.

static func is_level_completed(store: ProgressStore, campaign_id: String, level_id: String) -> bool:
	if store == null or campaign_id == "" or level_id == "":
		return false
	return store.stars(campaign_id, level_id) >= 1

static func is_chapter_unlocked(store: ProgressStore, campaign_id: String, chapters: Array, chapter_id: String) -> bool:
	if store == null or chapter_id == "":
		return false
	var target_idx := _chapter_index(chapters, chapter_id)
	if target_idx < 0:
		return false
	for i in target_idx:
		var ch: Dictionary = chapters[i]
		for lv in ch.get("levels", []):
			if bool(lv.get("mandatory", true)) and not is_level_completed(store, campaign_id, str(lv.get("id", ""))):
				return false
	return true

static func is_level_playable(store: ProgressStore, campaign_id: String, chapters: Array, level_id: String) -> bool:
	if store == null or level_id == "":
		return false
	var loc := _locate_level(chapters, level_id)
	if loc.is_empty():
		return false
	# R301-F04: previously completed valid levels remain replayable even if later catalog edits
	# insert new mandatory levels or reorder chapters; replay never unlocks other locked levels.
	if is_level_completed(store, campaign_id, level_id):
		return true
	var ch_idx: int = loc["chapter_idx"]
	var lv_idx: int = loc["level_idx"]
	var ch: Dictionary = chapters[ch_idx]
	if not is_chapter_unlocked(store, campaign_id, chapters, str(ch.get("id", ""))):
		return false
	if lv_idx == 0:
		return true
	var levels: Array = ch.get("levels", [])
	# A level is unlocked once the preceding mandatory level (or immediate predecessor if no
	# mandatory predecessor exists before it) is completed. Optional levels never block mandatory ones.
	for j in range(lv_idx - 1, -1, -1):
		var prev_lv: Dictionary = levels[j]
		if bool(prev_lv.get("mandatory", true)):
			return is_level_completed(store, campaign_id, str(prev_lv.get("id", "")))
	return true

## Returns the next required (mandatory) playable uncompleted level ID, or the last mandatory
## level ID if all mandatory levels are completed. Returns "" if chapters has no mandatory levels.
static func resume_level_id(store: ProgressStore, campaign_id: String, chapters: Array) -> String:
	var last_mandatory := ""
	for ch in chapters:
		if not is_chapter_unlocked(store, campaign_id, chapters, str(ch.get("id", ""))):
			break
		for lv in ch.get("levels", []):
			if not bool(lv.get("mandatory", true)):
				continue
			var lid := str(lv.get("id", ""))
			last_mandatory = lid
			if not is_level_completed(store, campaign_id, lid) and is_level_playable(store, campaign_id, chapters, lid):
				return lid
	return last_mandatory

## Returns the next authorized playable level ID after `current_level_id` (within the current
## chapter or into the next unlocked chapter), or "" when at the end of available content.
static func next_playable_level_id(store: ProgressStore, campaign_id: String, chapters: Array, current_level_id: String) -> String:
	var loc := _locate_level(chapters, current_level_id)
	if loc.is_empty():
		return ""
	var start_ch: int = loc["chapter_idx"]
	var start_lv: int = loc["level_idx"]
	for ch_idx in range(start_ch, chapters.size()):
		var ch: Dictionary = chapters[ch_idx]
		if not is_chapter_unlocked(store, campaign_id, chapters, str(ch.get("id", ""))):
			break
		var levels: Array = ch.get("levels", [])
		var first_lv := (start_lv + 1) if ch_idx == start_ch else 0
		for lv_idx in range(first_lv, levels.size()):
			var lid := str((levels[lv_idx] as Dictionary).get("id", ""))
			if is_level_playable(store, campaign_id, chapters, lid):
				return lid
	return ""

## Truthful completion breakdown for GameScreen Next-level navigation (R302-F04).
static func completion_state(store: ProgressStore, campaign_id: String, chapters: Array, current_level_id: String) -> Dictionary:
	var next_id := next_playable_level_id(store, campaign_id, chapters, current_level_id)
	var loc := _locate_level(chapters, current_level_id)
	if loc.is_empty():
		return {
			"next_level_id": "",
			"chapter_complete": false,
			"campaign_complete": false,
			"next_locked_by_catalog": false,
			"chapter_title": "",
		}
	var ch_idx: int = loc["chapter_idx"]
	var ch: Dictionary = chapters[ch_idx]
	var ch_complete := true
	for lv in ch.get("levels", []):
		if bool((lv as Dictionary).get("mandatory", true)) and not is_level_completed(store, campaign_id, str((lv as Dictionary).get("id", ""))):
			ch_complete = false
			break
	var all_done := all_mandatory_completed(store, campaign_id, chapters)
	var all_levels_done := all_levels_completed(store, campaign_id, chapters)
	var next_locked := next_id == "" and ch_complete and (ch_idx + 1 < chapters.size()) and not is_chapter_unlocked(store, campaign_id, chapters, str((chapters[ch_idx + 1] as Dictionary).get("id", "")))
	return {
		"next_level_id": next_id,
		"chapter_complete": ch_complete,
		"campaign_complete": all_done,
		"all_levels_complete": all_levels_done,
		"next_locked_by_catalog": next_locked,
		"chapter_title": str(ch.get("title", "")),
	}

static func all_levels_completed(store: ProgressStore, campaign_id: String, chapters: Array) -> bool:
	if store == null or chapters.is_empty():
		return false
	var found := false
	for ch in chapters:
		for lv in ch.get("levels", []):
			found = true
			if not is_level_completed(store, campaign_id, str(lv.get("id", ""))):
				return false
	return found

static func all_mandatory_completed(store: ProgressStore, campaign_id: String, chapters: Array) -> bool:
	if store == null or chapters.is_empty():
		return false
	var found_mandatory := false
	for ch in chapters:
		for lv in ch.get("levels", []):
			if bool(lv.get("mandatory", true)):
				found_mandatory = true
				if not is_level_completed(store, campaign_id, str(lv.get("id", ""))):
					return false
	return found_mandatory

static func _chapter_index(chapters: Array, chapter_id: String) -> int:
	for i in chapters.size():
		if chapters[i] is Dictionary and str(chapters[i].get("id", "")) == chapter_id:
			return i
	return -1

static func _locate_level(chapters: Array, level_id: String) -> Dictionary:
	for i in chapters.size():
		if not (chapters[i] is Dictionary):
			continue
		var levels: Array = chapters[i].get("levels", [])
		for j in levels.size():
			if levels[j] is Dictionary and str(levels[j].get("id", "")) == level_id:
				return {"chapter_idx": i, "level_idx": j}
	return {}
