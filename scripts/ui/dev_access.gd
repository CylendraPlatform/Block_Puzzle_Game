class_name DevAccess
extends RefCounted
## Player release builds hide development tools. The editor and the v2 pilot
## are available in the Godot editor, in a debug export, or when the game is
## launched with the user arg `--dev`. A release export stays hidden.
## force: -1 automatic, 0 off, 1 on (layout tests).

static var force := -1

static func enabled() -> bool:
	if bool(ProjectSettings.get_setting("gameplay/hide_dev_routes", false)) or OS.has_feature("player_diag") or OS.has_feature("pt14a_review") or OS.has_feature("pt15a_pilot") or OS.has_feature("pt15b_lab") or OS.has_feature("pt15c_review") or OS.has_feature("pt15d_review") or OS.has_feature("pt15e_review") or OS.has_feature("pt15f_review") or OS.has_feature("pt15g_review") or OS.has_feature("pt15h_review") or OS.has_feature("pt15i_review") or OS.has_feature("pt15j_review") or OS.has_feature("pt15k_review"):
		return false
	if force == 0:
		return false
	if force == 1:
		return true
	if OS.has_feature("editor") or OS.is_debug_build():
		return true
	for arg in OS.get_cmdline_user_args():
		if arg == "--dev":
			return true
	return false
