extends RefCounted
class_name Difficulty

const BASE_SPEED := 14.0
const MAX_SPEED := 28.0
const RAMP_SECONDS := 90.0
const INTRO_SAFE_SECONDS := 5.0
const PLAYER_START_Z := 4.0


func intro_safe_until_z() -> float:
	return PLAYER_START_Z + BASE_SPEED * INTRO_SAFE_SECONDS


func speed_at(elapsed: float) -> float:
	var t := clampf(elapsed / RAMP_SECONDS, 0.0, 1.0)
	return lerpf(BASE_SPEED, MAX_SPEED, t)


func tier_at(elapsed: float) -> int:
	if elapsed < 25.0:
		return 0
	if elapsed < 55.0:
		return 1
	return 2
