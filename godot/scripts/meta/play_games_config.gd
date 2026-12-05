extends RefCounted
class_name PlayGamesConfig

## Package: com.alpine.rush
## Replace these IDs after creating Play Games Services in the Play Console.
## Own Cloud / Play Games project alpine-rush-pgs — not Lumina Sudoku or PingPong.
const GAME_ID := "53786491331"
const LEADERBOARD_DISTANCE := "CgkIw_Oyr8gBEAIQAA"

const ACH_FIRST_RIDE := "CgkIw_Oyr8gBEAIQAQ"
const ACH_COINS_50 := "CgkIw_Oyr8gBEAIQAg"
const ACH_COINS_200 := "CgkIw_Oyr8gBEAIQCg"
const ACH_DISTANCE_100 := "CgkIw_Oyr8gBEAIQAw"
const ACH_DISTANCE_500 := "CgkIw_Oyr8gBEAIQBA"
const ACH_DISTANCE_1000 := "CgkIw_Oyr8gBEAIQBQ"
const ACH_FIRST_MAGNET := "CgkIw_Oyr8gBEAIQBg"
const ACH_FIRST_BOOST := "CgkIw_Oyr8gBEAIQBw"
const ACH_BUY_SKIN := "CgkIw_Oyr8gBEAIQCQ"
const ACH_SLIDE_10 := "CgkIw_Oyr8gBEAIQCA"

const FIREBASE_API_KEY := "YOUR_FIREBASE_API_KEY"
const FIREBASE_PROJECT := "lumina-sudoku-80585"
const PRIVACY_URL := "https://lumina-sudoku-80585.web.app/alpine-rush"
const TERMS_URL := "https://lumina-sudoku-80585.web.app/alpine-rush-terms"
const CONTACT_EMAIL := "florianmarx75@gmail.com"


static func is_configured() -> bool:
	return not GAME_ID.begins_with("REPLACE_") and not LEADERBOARD_DISTANCE.begins_with("REPLACE_")
