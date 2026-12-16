class_name EconomyConfig
extends RefCounted
## Versioned PT-03 offline economy configuration.
## Separate from real-money IAP entitlements (user://entitlements.save).

const ECONOMY_VERSION := "1.0.0"

const STARTING_BALANCE := 100
const FIRST_CLEAR_REWARD := 10
const SECOND_STAR_BONUS := 5
const THIRD_STAR_BONUS := 10
const CHAPTER_COMPLETION_REWARD := 50

const HINT_COST := 30
const BOOSTER_COST := 50
const UNDO_COST := 0

const BOOSTER_EXTRA_TIME := "extra_time"
const BOOSTER_FREEZE_TIMER := "freeze_timer"
const EXTRA_TIME_SECONDS := 15
const FREEZE_TIMER_SECONDS := 10

const VALID_BOOSTERS := [BOOSTER_EXTRA_TIME, BOOSTER_FREEZE_TIMER]

const REWARD_NEWLY_CREDITED := "newly_credited"
const REWARD_ALREADY_COLLECTED := "already_collected"
const REWARD_PENDING_SETTLEMENT := "pending_settlement"
const REWARD_UNAVAILABLE := "unavailable"

static func stars_cumulative_reward(stars: int) -> int:
	if stars <= 0:
		return 0
	var total := FIRST_CLEAR_REWARD
	if stars >= 2:
		total += SECOND_STAR_BONUS
	if stars >= 3:
		total += THIRD_STAR_BONUS
	return total

static func booster_price(item: String) -> int:
	if item in VALID_BOOSTERS:
		return BOOSTER_COST
	return -1

static func booster_label(item: String) -> String:
	if item == BOOSTER_EXTRA_TIME:
		return "+%ds Time" % EXTRA_TIME_SECONDS
	if item == BOOSTER_FREEZE_TIMER:
		return "Freeze %ds" % FREEZE_TIMER_SECONDS
	return item
