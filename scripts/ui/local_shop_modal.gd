class_name LocalShopModal
extends RefCounted
## Offline PT-03 Local Shop Modal (CGES CL-1 Light).
## Sells Extra Time (+15s) and Freeze Timer (10s) boosters for offline coins only.
## Never uses real-money IAP, ads, or fake balances.

static func open(parent: Control, on_changed := Callable()) -> PanelContainer:
	var overlay := ColorRect.new()
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.color = Color(0.06, 0.08, 0.14, 0.65)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	parent.add_child(overlay)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)

	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", TD35Theme.parchment_card(22))
	card.custom_minimum_size = Vector2(330, 0)
	center.add_child(card)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	card.add_child(box)

	var title := UIKit.wrapping_label("Workshop Shop", 22, TD35Theme.INK_DARK)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)

	var bal_row := HBoxContainer.new()
	bal_row.alignment = BoxContainer.ALIGNMENT_CENTER
	bal_row.add_theme_constant_override("separation", 6)
	bal_row.add_child(TD35Theme.make_art_rect("res://assets/art08/ui/currency/coin_stack.png", Vector2(28, 28)))
	var bal_lbl := UIKit.wrapping_label("", 18, TD35Theme.WOOD_DARK)
	bal_lbl.autowrap_mode = TextServer.AUTOWRAP_OFF
	bal_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bal_lbl.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	bal_row.add_child(bal_lbl)
	box.add_child(bal_row)

	var note_lbl := UIKit.wrapping_label("Earn coins by clearing levels & chapters. Undo is always free.", 13, TD35Theme.INK_MUTED)
	note_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(note_lbl)

	var feedback_lbl := UIKit.wrapping_label("", 14, TD35Theme.INK_DARK)
	feedback_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	feedback_lbl.visible = false
	box.add_child(feedback_lbl)

	var rows := {}
	var feedback_lbl_ref := feedback_lbl
	var refresh_ref := Callable()
	for item in [EconomyConfig.BOOSTER_EXTRA_TIME, EconomyConfig.BOOSTER_FREEZE_TIMER]:
		var item_id: String = item
		var item_card := PanelContainer.new()
		item_card.add_theme_stylebox_override("panel", TD35Theme.round_box(Color(0.95, 0.90, 0.80, 1.0), 14))
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		var vfx_icon := "res://assets/art08/vfx/sparkle.png" if item_id == EconomyConfig.BOOSTER_EXTRA_TIME else "res://assets/art08/vfx/freeze_flake.png"
		row.add_child(TD35Theme.make_art_rect(vfx_icon, Vector2(36, 36)))
		var info := UIKit.wrapping_label("", 15, TD35Theme.INK_DARK)
		info.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var buy_btn := UIKit.button("Buy %dc" % EconomyConfig.BOOSTER_COST, func() -> void:
			var prog := parent.get_tree().get_root().get_node_or_null("Progress")
			var econ: EconomyStore = prog.economy() if prog != null else null
			if econ == null:
				return
			var res := econ.purchase_booster(item_id, 1)
			feedback_lbl_ref.visible = true
			if res["status"] == "ok":
				feedback_lbl_ref.text = "Purchased %s!" % EconomyConfig.booster_label(item_id)
				var audio := parent.get_tree().get_root().get_node_or_null("Audio")
				if audio:
					audio.sfx("coin_credit")
			elif res["status"] == "insufficient_funds":
				feedback_lbl_ref.text = "Not enough coins (need %d)." % EconomyConfig.BOOSTER_COST
			else:
				feedback_lbl_ref.text = "Purchase unavailable (%s)." % str(res["status"])
			if refresh_ref.is_valid():
				refresh_ref.call()
			if on_changed.is_valid():
				on_changed.call())
		TD35Theme.style_warm_button(buy_btn, "gold")
		buy_btn.custom_minimum_size = Vector2(96, 44)
		buy_btn.add_theme_font_size_override("font_size", 14)
		row.add_child(info)
		row.add_child(buy_btn)
		item_card.add_child(row)
		box.add_child(item_card)
		rows[item] = {"info": info, "btn": buy_btn}

	var hint_card := HBoxContainer.new()
	hint_card.alignment = BoxContainer.ALIGNMENT_CENTER
	hint_card.add_theme_constant_override("separation", 6)
	hint_card.add_child(TD35Theme.make_art_rect("res://assets/art08/ui/hud/hint_bubble.png", Vector2(28, 22)))
	var hint_row := UIKit.wrapping_label("In-Level Hint: %d Coins (used inside a puzzle)" % EconomyConfig.HINT_COST, 13, TD35Theme.INK_MUTED)
	hint_row.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint_card.add_child(hint_row)
	box.add_child(hint_card)

	var close_btn := UIKit.button("Close", func() -> void:
		overlay.queue_free()
		if on_changed.is_valid():
			on_changed.call())
	TD35Theme.style_warm_button(close_btn, "secondary")
	box.add_child(close_btn)

	var refresh_ui := func() -> void:
		var prog := parent.get_tree().get_root().get_node_or_null("Progress")
		var econ: EconomyStore = prog.economy() if prog != null else null
		if econ == null:
			bal_lbl.text = "Wallet unavailable"
			for item in rows.keys():
				(rows[item]["btn"] as Button).disabled = true
			return
		bal_lbl.text = "Coins: %d" % econ.balance
		for item in rows.keys():
			var cnt := econ.booster_count(item)
			(rows[item]["info"] as Label).text = "%s (Owned: %d)" % [EconomyConfig.booster_label(item), cnt]
			(rows[item]["btn"] as Button).disabled = econ.read_only or econ.balance < EconomyConfig.BOOSTER_COST

	refresh_ref = refresh_ui
	refresh_ui.call()
	return card
