/// Shared base for the growths. Kept apart from /obj/structure/vine, whose controller always makes an evil tree.
/obj/structure/black_briar
	name = "black briar"
	desc = "Black thorns, wound tight around one another."
	icon = 'icons/effects/black_briar.dmi'
	icon_state = "BriarHvy1"
	anchored = TRUE
	density = FALSE
	layer = SPACEVINE_LAYER
	blade_dulling = DULLING_CUT
	/// Rosas left behind when cut down
	var/rosa_count = 0
	/// Percent chance to leave them
	var/rosa_chance = 100

/// Leaves rosas behind when cut down. Burning it, or clearing thorns by killing their heart, leaves nothing.
/obj/structure/black_briar/obj_destruction(damage_flag)
	if(damage_flag != "fire" && damage_flag != "acid" && prob(rosa_chance))
		for(var/count in 1 to rosa_count)
			new /obj/item/black_briar_rosa(drop_location())
	return ..()

/// A patch of thorns. Belongs to one heart and dies with it.
/obj/structure/black_briar/thorns
	name = "black briar thorns"
	max_integrity = BRIAR_THORN_INTEGRITY
	rosa_count = 1
	rosa_chance = BRIAR_THORN_ROSA_CHANCE
	resistance_flags = FLAMMABLE
	/// Heart that grew this patch
	var/obj/structure/black_briar/heart/heart
	/// Whether this patch counts toward the town's warnings
	var/in_town = FALSE

/// Links the patch to its heart and makes it infectious
/obj/structure/black_briar/thorns/Initialize(mapload, obj/structure/black_briar/heart/new_heart)
	. = ..()
	icon_state = pick("BriarLight1", "BriarMed1", "BriarHvy1")
	setDir(pick(GLOB.cardinals))
	SSblack_briar.thorn_count++
	in_town = is_in_roguetown(src)
	if(in_town)
		SSblack_briar.town_thorn_count++
	AddComponent(/datum/component/black_briar_contact, TRUE, TRUE)
	if(new_heart)
		heart = new_heart
		LAZYADD(heart.thorns, src)
		LAZYADD(heart.edge_thorns, src)
	else
		SSblack_briar.wild_thorns += src

/// Unlinks the patch from its heart, and lets its neighbors grow back into the gap
/obj/structure/black_briar/thorns/Destroy()
	SSblack_briar.thorn_count--
	if(in_town)
		SSblack_briar.town_thorn_count--
	if(heart)
		LAZYREMOVE(heart.thorns, src)
		LAZYREMOVE(heart.edge_thorns, src)
		heart = null
	else
		SSblack_briar.wild_thorns -= src
	for(var/direction in GLOB.cardinals)
		var/obj/structure/black_briar/thorns/neighbor = locate() in get_step(src, direction)
		if(neighbor?.heart && !QDELETED(neighbor.heart))
			LAZYOR(neighbor.heart.edge_thorns, neighbor)
	return ..()

/// The source of a patch of Briar, sometimes with a body inside
/obj/structure/black_briar/heart
	name = "black briar heart"
	desc = "A knot of black thorns crowned with rosas, swelling and settling like something breathing."
	icon_state = "cursedrosa2"
	density = TRUE
	max_integrity = BRIAR_HEART_INTEGRITY
	rosa_count = BRIAR_HEART_ROSAS
	resistance_flags = FIRE_PROOF
	/// Every patch this heart has grown
	var/list/obj/structure/black_briar/thorns/thorns
	/// Patches that may still have open ground beside them. Only these are checked when growing.
	var/list/obj/structure/black_briar/thorns/edge_thorns
	/// What planted this heart, for the logs
	var/cause = "unknown"
	/// How long this heart has been alive, not counting time spent paused
	var/age = 0
	/// Time left before it starts to age and grow
	var/dormancy = 0
	/// Fraction of a thorn carried over between fires
	var/growth_progress = 0
	/// The bloomed host held inside, if there is one
	var/mob/living/host
	/// Picture of the host, shown behind the thorns
	var/mutable_appearance/host_appearance

/// Registers with the subsystem
/obj/structure/black_briar/heart/Initialize(mapload)
	. = ..()
	SSblack_briar.hearts += src
	AddComponent(/datum/component/black_briar_contact, FALSE, TRUE)

/// Kills every thorn it grew and frees the body inside
/obj/structure/black_briar/heart/Destroy()
	SSblack_briar.hearts -= src
	release_host()
	var/list/dying_thorns = thorns
	thorns = null
	edge_thorns = null
	for(var/obj/structure/black_briar/thorns/patch as anything in dying_thorns)
		patch.heart = null
		qdel(patch)
	return ..()

/// New thorns per minute at the heart's current age
/obj/structure/black_briar/heart/proc/get_growth_rate()
	if(age >= BRIAR_HEART_AGE_FAST)
		return BRIAR_GROWTH_FAST
	if(age >= BRIAR_HEART_AGE_MEDIUM)
		return BRIAR_GROWTH_MEDIUM
	return BRIAR_GROWTH_SLOW

/// Grows up to budget thorns for the time that has passed. Returns how many were grown.
/obj/structure/black_briar/heart/proc/grow(elapsed, budget)
	. = 0
	growth_progress += get_growth_rate() * elapsed / (1 MINUTES)
	while(growth_progress >= 1 && . < budget && grow_thorn())
		growth_progress--
		.++
	growth_progress = min(growth_progress, 1) // A blocked or starved heart does not save up for a burst

/// Grows one patch of thorns on a random open tile beside the Briar. Returns FALSE if there was no room.
/obj/structure/black_briar/heart/proc/grow_thorn()
	for(var/attempt in 1 to BRIAR_GROWTH_ATTEMPTS)
		var/obj/structure/black_briar/source = length(edge_thorns) ? pick(edge_thorns) : src
		var/list/open_turfs = list()
		var/worth_keeping = FALSE
		for(var/direction in GLOB.cardinals)
			var/turf/neighbor = get_step(source, direction)
			if(!can_grow_onto(neighbor))
				continue
			worth_keeping = TRUE
			if(!neighbor.is_blocked_turf(exclude_mobs = TRUE))
				open_turfs += neighbor
		if(length(open_turfs))
			new /obj/structure/black_briar/thorns(pick(open_turfs), src)
			return TRUE
		if(source == src)
			return FALSE
		// Doors open and furniture moves, so only patches that are hemmed in for good leave the edge
		if(!worth_keeping)
			LAZYREMOVE(edge_thorns, source)
	return FALSE

/// Whether thorns could ever take a turf, ignoring doors and other objects that may move out of the way
/obj/structure/black_briar/heart/proc/can_grow_onto(turf/target)
	if(!isopenturf(target) || istype(target, /turf/open/water) || istype(target, /turf/open/lava) || istype(target, /turf/open/transparent))
		return FALSE
	if(target in SSjob.latejoin_trackers)
		return FALSE
	for(var/atom/movable/thing as anything in target)
		if(istype(thing, /obj/structure/black_briar) || istype(thing, /obj/effect/landmark/start) || istype(thing, /obj/structure/fluff/traveltile))
			return FALSE
	return TRUE

/// Takes a bloomed body into the heart. It cannot be revived, looted or rot until it is freed.
/obj/structure/black_briar/heart/proc/hold_host(mob/living/new_host)
	new_host.buckled?.unbuckle_mob(new_host, TRUE)
	new_host.pulledby?.stop_pulling()
	host_appearance = new(new_host)
	host_appearance.transform = matrix()
	host_appearance.pixel_x = 0
	host_appearance.pixel_y = 0
	host_appearance.plane = FLOAT_PLANE
	host_appearance.layer = FLOAT_LAYER
	underlays += host_appearance
	host = new_host
	host.forceMove(src)

/// Frees the body inside at the middle threshold, so it can be revived and still has time to be cured
/obj/structure/black_briar/heart/proc/release_host()
	if(!host)
		return
	var/mob/living/freed_host = host
	freed_host.forceMove(drop_location())
	for(var/datum/wound/black_briar/infected_limb in freed_host.get_wounds())
		if(infected_limb.get_infection_fraction() > BRIAR_THRESHOLD_MIDDLE)
			infected_limb.set_infection_fraction(BRIAR_THRESHOLD_MIDDLE)
	freed_host.visible_message(span_notice("The roots let go of [freed_host]."))
	log_game("BLACK BRIAR: [key_name(freed_host)] freed from a heart at [AREACOORD(freed_host)]")

/// Forgets the host however they left
/obj/structure/black_briar/heart/Exited(atom/movable/gone, atom/new_loc)
	. = ..()
	if(gone != host)
		return
	underlays -= host_appearance
	host_appearance = null
	host = null

/// Anyone brought back to life inside, such as by an admin, can break out
/obj/structure/black_briar/heart/relaymove(mob/living/user, direction)
	if(user == host && user.stat == CONSCIOUS)
		release_host()

/// Explosions hurt the heart, not the body inside
/obj/structure/black_briar/heart/contents_explosion(severity, target)
	return

/// Names whoever is held inside
/obj/structure/black_briar/heart/examine(mob/user)
	. = ..()
	if(host)
		. += span_warning("[host] hangs among the roots. Only destroying the heart will free the body.")
	if(dormancy > 0)
		. += span_notice("It has only just bloomed, and has not begun to spread.")
