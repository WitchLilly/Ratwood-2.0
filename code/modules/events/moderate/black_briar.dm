/// Turfs where the event may plant a heart
GLOBAL_LIST_EMPTY(black_briar_markers)

/// Mappers place these in alleys, gardens, cellars and graveyards, away from spawn points
/obj/effect/landmark/events/black_briar
	name = "black briar"
	icon_state = "generic_event"

/// Records the turf, then removes the marker
/obj/effect/landmark/events/black_briar/Initialize(mapload)
	. = ..()
	GLOB.black_briar_markers += get_turf(src)
	return INITIALIZE_HINT_QDEL

/datum/round_event_control/black_briar
	name = "Black Briar"
	track = EVENT_TRACK_MODERATE
	typepath = /datum/round_event/black_briar
	weight = 2
	max_occurrences = 0 // TODO (PR 3): set to 1 once treatment and the purge both work
	min_players = 20
	earliest_start = 40 MINUTES
	tags = list(
		TAG_NATURE,
		TAG_CURSE,
		TAG_MEDICAL,
		TAG_WIDESPREAD,
	)

/// A map without markers never rolls the event
/datum/round_event_control/black_briar/canSpawnEvent(players_amt, gamemode, fake_check)
	if(!length(GLOB.black_briar_markers))
		return FALSE
	return ..()

/datum/round_event/black_briar

/// Plants one heart at a random marker. The town is not told.
/datum/round_event/black_briar/start()
	if(!length(GLOB.black_briar_markers))
		message_admins("The Black Briar event was run on a map with no Black Briar markers, so nothing was planted.")
		return
	SSblack_briar.plant_heart(pick(GLOB.black_briar_markers), "random event")
	// TODO (PR 3): start the heart off with a few thorns around it
