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

/// A patch of thorns. Belongs to one heart and dies with it.
/obj/structure/black_briar/thorns
	name = "black briar thorns"
	max_integrity = BRIAR_THORN_INTEGRITY
	resistance_flags = FLAMMABLE
	/// Heart that grew this patch
	var/obj/structure/black_briar/heart/heart

/// Links the patch to its heart and makes it infectious
/obj/structure/black_briar/thorns/Initialize(mapload, obj/structure/black_briar/heart/new_heart)
	. = ..()
	icon_state = pick("BriarLight1", "BriarMed1", "BriarHvy1")
	setDir(pick(GLOB.cardinals))
	SSblack_briar.thorn_count++
	AddComponent(/datum/component/black_briar_contact, TRUE, TRUE)
	if(new_heart)
		heart = new_heart
		LAZYADD(heart.thorns, src)
		LAZYADD(heart.edge_thorns, src)

/// Unlinks the patch from its heart
/obj/structure/black_briar/thorns/Destroy()
	SSblack_briar.thorn_count--
	if(heart)
		LAZYREMOVE(heart.thorns, src)
		LAZYREMOVE(heart.edge_thorns, src)
		heart = null
	// TODO (PR 3): put neighboring patches back on edge_thorns so the gap can regrow
	// TODO (PR 2): chance to drop a rosa when cut rather than burned or cleared with the heart
	return ..()

/// The source of a patch of Briar, sometimes with a body inside
/obj/structure/black_briar/heart
	name = "black briar heart"
	desc = "A knot of black thorns crowned with rosas, swelling and settling like something breathing."
	icon_state = "cursedrosa2"
	density = TRUE
	max_integrity = BRIAR_HEART_INTEGRITY
	resistance_flags = FIRE_PROOF
	/// Every patch this heart has grown
	var/list/obj/structure/black_briar/thorns/thorns
	/// Patches that may still have open ground beside them. Only these are checked when growing.
	var/list/obj/structure/black_briar/thorns/edge_thorns
	/// How long this heart has been alive, not counting time spent paused
	var/age = 0
	/// Fraction of a thorn carried over between fires
	var/growth_progress = 0
	/// The bloomed host held inside, if there is one
	var/mob/living/host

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
	// TODO (PR 3): add get_growth_rate() * (elapsed / (1 MINUTES)) to growth_progress and spend whole points on
	// new thorns beside edge_thorns, or beside the heart if it has none. Drop patches with no open neighbor.
	return 0

/// Whether thorns may take a turf
/obj/structure/black_briar/heart/proc/can_grow_onto(turf/target)
	// TODO (PR 3): refuse walls, closed doors, turfs that already hold Briar, and player spawn tiles
	return FALSE

/// Seats a bloomed body inside the heart
/obj/structure/black_briar/heart/proc/hold_host(mob/living/new_host)
	// TODO (PR 3): buckle the body, set host, and make can_be_revived() refuse while a heart holds the body
	return

/// Frees the body inside at the middle threshold, so it can be revived and still has time to be cured
/obj/structure/black_briar/heart/proc/release_host()
	// TODO (PR 3): unbuckle the body and set its root to BRIAR_THRESHOLD_MIDDLE
	host = null
