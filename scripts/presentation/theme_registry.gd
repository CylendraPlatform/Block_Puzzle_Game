class_name ThemeRegistry
extends RefCounted
## Appearance ids to theme tokens (GP-1 plan section 1). Data only. `resolve` never fails: an
## unknown id, or a theme that is not available yet (Midnight Glass), gives Carved Pearl.

const DEFAULT := "carved_pearl"
const IDS := ["carved_pearl", "midnight_glass"]

static func tokens(id: String) -> ThemeTokens:
	match id:
		"carved_pearl":
			return ThemeTokens.carved_pearl()
		"midnight_glass":
			return ThemeTokens.midnight_glass()
	return null

static func is_available(id: String) -> bool:
	var t := tokens(id)
	return t != null and t.available

## The id actually used for `id`: itself when available, otherwise the default.
static func resolve_id(id: String) -> String:
	return id if is_available(id) else DEFAULT

static func resolve(id: String) -> ThemeTokens:
	return tokens(resolve_id(id))
