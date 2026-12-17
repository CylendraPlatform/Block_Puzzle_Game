class_name LocalShopModal
extends RefCounted
## Offline PT-05D-B Workshop Shop (06_WORKSHOP_SHOP).
## Sells Extra Time (+15s) and Freeze Timer (10s) boosters for offline coins only.
## Hint card is Info Only. Never uses real-money IAP, ads, or fake balances.

static func open(parent: Control, on_changed := Callable()) -> Control:
	var overlay := Control.new()
	UIKit.fill(overlay)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	parent.add_child(overlay)

	TD35Theme.make_workshop_bg(overlay)
	if ResourceLoader.exists("res://assets/art08/backgrounds/workshop_frame_rgba.png"):
		var fr := TextureRect.new()
		fr.texture = load("res://assets/art08/backgrounds/workshop_frame_rgba.png")
		UIKit.fill(fr)
		fr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		fr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		fr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		overlay.add_child(fr)
	var dim := ColorRect.new()
	dim.color = Color(0.04, 0.06, 0.14, 0.45)
	UIKit.fill(dim)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(dim)

	var s := BSDesign.ui_scale(parent)
	var safe := SafeArea.new()
	overlay.add_child(safe)
	var root_col := UIKit.column(safe)
	root_col.add_theme_constant_override("separation", BSDesign.px(10.0, s))

	var close_cb := func() -> void:
		overlay.queue_free()
		if on_changed.is_valid():
			on_changed.call()

	# Top bar: Back (left) + Wallet (right)
	var top_bar := HBoxContainer.new()
	top_bar.add_child(BSDesign.make_circular_icon_btn("res://assets/art08/ui/icons/back.png", "Back", close_cb, "Back", s))
	var top_sp := Control.new()
	top_sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_bar.add_child(top_sp)
	var wallet := BSDesign.make_wallet_pill(Callable(), s)
	var bal_lbl: Label = wallet["label"]
	top_bar.add_child(wallet["panel"])
	root_col.add_child(top_bar)

	# Logo + Wood Title Panel
	var logo := TD35Theme.make_art_rect("res://assets/art08/brand/blockscapes_logo.png", Vector2(210.0 * s, 68.0 * s))
	logo.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	root_col.add_child(logo)

	var title_info := BSDesign.make_title_panel("Workshop Shop", "Spend coins on boosters", true, s)
	var title_panel: PanelContainer = title_info["panel"]
	title_panel.custom_minimum_size = Vector2(260.0 * s, 56.0 * s)
	root_col.add_child(title_panel)

	var feedback_lbl := UIKit.wrapping_label("", BSDesign.px(14.0, s), BSDesign.GOLD_300)
	BSDesign.apply_label(feedback_lbl, BSDesign.px(14.0, s), 700, BSDesign.GOLD_300, true)
	feedback_lbl.visible = false
	root_col.add_child(feedback_lbl)

	var list_center := CenterContainer.new()
	list_center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	list_center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_col.add_child(list_center)

	var list_scroll := ScrollContainer.new()
	list_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	list_scroll.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	list_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	list_center.add_child(list_scroll)
	list_center.resized.connect(func() -> void:
		list_scroll.custom_minimum_size = Vector2(minf(320.0 * s, maxf(200.0, list_center.size.x - 16.0 * s)), maxf(240.0 * s, list_center.size.y)))

	var list_box := VBoxContainer.new()
	list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list_box.add_theme_constant_override("separation", BSDesign.px(12.0, s))
	list_scroll.add_child(list_box)

	var rows := {}
	var refresh_ref := Callable()
	var items := [
		{"id": EconomyConfig.BOOSTER_EXTRA_TIME, "name": "Extra Time", "desc": "Adds %d seconds to a timed challenge" % EconomyConfig.EXTRA_TIME_SECONDS, "icon": "res://assets/art08/boosters/extra_time_normal.png"},
		{"id": EconomyConfig.BOOSTER_FREEZE_TIMER, "name": "Freeze", "desc": "Stops the timer for %d seconds" % EconomyConfig.FREEZE_TIMER_SECONDS, "icon": "res://assets/art08/boosters/freeze_normal.png"},
	]
	for spec in items:
		var item_id: String = spec["id"]
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", BSDesign.box(Color("#1A3170"), BSDesign.px(16.0, s), BSDesign.GOLD_500, BSDesign.px(2.0, s), BSDesign.px(3.0, s), BSDesign.px(14.0, s), BSDesign.px(12.0, s)))
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", BSDesign.px(12.0, s))
		row.add_child(TD35Theme.make_art_rect(spec["icon"], Vector2(56.0 * s, 56.0 * s)))

		var text_col := VBoxContainer.new()
		text_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		text_col.add_theme_constant_override("separation", BSDesign.px(2.0, s))
		var nm := Label.new()
		nm.text = spec["name"]
		BSDesign.apply_label(nm, BSDesign.px(18.0, s), 800, BSDesign.TEXT_ON_DARK, true)
		text_col.add_child(nm)
		var desc := UIKit.wrapping_label(spec["desc"], BSDesign.px(14.0, s), BSDesign.TEXT_MUTED)
		BSDesign.apply_label(desc, BSDesign.px(14.0, s), 600, BSDesign.TEXT_MUTED, false)
		desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		text_col.add_child(desc)
		var owned_lbl := Label.new()
		BSDesign.apply_label(owned_lbl, BSDesign.px(14.0, s), 700, BSDesign.GOLD_300, false)
		text_col.add_child(owned_lbl)
		row.add_child(text_col)

		var buy_btn := UIKit.button("Buy %dc" % EconomyConfig.BOOSTER_COST, func() -> void:
			var prog := parent.get_tree().get_root().get_node_or_null("Progress")
			var econ: EconomyStore = prog.economy() if prog != null else null
			if econ == null:
				return
			var res := econ.purchase_booster(item_id, 1)
			feedback_lbl.visible = true
			if res["status"] == "ok":
				feedback_lbl.text = "Purchased %s!" % EconomyConfig.booster_label(item_id)
				var audio := parent.get_tree().get_root().get_node_or_null("Audio")
				if audio:
					audio.sfx("coin_credit")
			elif res["status"] == "insufficient_funds":
				feedback_lbl.text = "Not enough coins (need %d)." % EconomyConfig.BOOSTER_COST
			else:
				feedback_lbl.text = "Purchase unavailable (%s)." % str(res["status"])
			if refresh_ref.is_valid():
				refresh_ref.call()
			if on_changed.is_valid():
				on_changed.call())
		BSDesign.style_primary_btn(buy_btn, 15, s)
		buy_btn.custom_minimum_size = Vector2(104.0 * s, 48.0 * s)
		buy_btn.size_flags_horizontal = Control.SIZE_SHRINK_END
		buy_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		if ResourceLoader.exists("res://assets/art08/ui/currency/coin_single.png"):
			buy_btn.icon = load("res://assets/art08/ui/currency/coin_single.png")
			buy_btn.expand_icon = true
		row.add_child(buy_btn)
		card.add_child(row)
		list_box.add_child(card)
		rows[item_id] = {"owned": owned_lbl, "btn": buy_btn}

	# Hint Info-Only Card
	var hint_card := PanelContainer.new()
	hint_card.add_theme_stylebox_override("panel", BSDesign.box(Color("#1A3170"), BSDesign.px(16.0, s), BSDesign.GOLD_500, BSDesign.px(2.0, s), BSDesign.px(3.0, s), BSDesign.px(14.0, s), BSDesign.px(12.0, s)))
	var hrow := HBoxContainer.new()
	hrow.add_theme_constant_override("separation", BSDesign.px(12.0, s))
	hrow.add_child(TD35Theme.make_art_rect("res://assets/art08/boosters/hint_normal.png", Vector2(56.0 * s, 56.0 * s)))
	var hcol := VBoxContainer.new()
	hcol.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hcol.add_theme_constant_override("separation", BSDesign.px(2.0, s))
	var hnm := Label.new()
	hnm.text = "Hint"
	BSDesign.apply_label(hnm, BSDesign.px(18.0, s), 800, BSDesign.TEXT_ON_DARK, true)
	hcol.add_child(hnm)
	var hdesc := UIKit.wrapping_label("Available inside gameplay · %d coins per hint\nUse inside gameplay · not sold here" % EconomyConfig.HINT_COST, BSDesign.px(14.0, s), BSDesign.TEXT_MUTED)
	BSDesign.apply_label(hdesc, BSDesign.px(14.0, s), 600, BSDesign.TEXT_MUTED, false)
	hdesc.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	hcol.add_child(hdesc)
	hrow.add_child(hcol)
	hint_card.add_child(hrow)
	list_box.add_child(hint_card)

	var close_btn := UIKit.button("Back to Workshop", close_cb)
	BSDesign.style_secondary_btn(close_btn, 16, s)
	close_btn.custom_minimum_size = Vector2(220.0 * s, 50.0 * s)
	close_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	if ResourceLoader.exists("res://assets/art08/ui/icons/back.png"):
		close_btn.icon = load("res://assets/art08/ui/icons/back.png")
		close_btn.expand_icon = true
	root_col.add_child(close_btn)

	var refresh_ui := func() -> void:
		var prog := parent.get_tree().get_root().get_node_or_null("Progress")
		var econ: EconomyStore = prog.economy() if prog != null else null
		if econ == null:
			bal_lbl.text = "--"
			for item in rows.keys():
				(rows[item]["btn"] as Button).disabled = true
			return
		bal_lbl.text = "Coins: %d" % econ.balance
		for item in rows.keys():
			var cnt := econ.booster_count(item)
			(rows[item]["owned"] as Label).text = "Owned: %d" % cnt
			var btn: Button = rows[item]["btn"]
			btn.disabled = econ.read_only or econ.balance < EconomyConfig.booster_price(item)
	refresh_ref = refresh_ui
	refresh_ui.call()
	return overlay
