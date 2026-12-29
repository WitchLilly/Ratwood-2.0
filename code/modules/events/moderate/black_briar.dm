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
	max_occurrences = 1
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

/// Plants one heart with a few thorns at a random marker. The town is not told.
/datum/round_event/black_briar/start()
	if(!length(GLOB.black_briar_markers))
		message_admins("The Black Briar event was run on a map with no Black Briar markers, so nothing was planted.")
		return
	var/list/clear_markers = list()
	for(var/turf/marker as anything in GLOB.black_briar_markers)
		if(isopenturf(marker) && !marker.is_blocked_turf())
			clear_markers += marker
	var/obj/structure/black_briar/heart/heart = SSblack_briar.plant_heart(pick(length(clear_markers) ? clear_markers : GLOB.black_briar_markers), "random event")
	for(var/count in 1 to BRIAR_EVENT_THORNS)
		heart.grow_thorn()
