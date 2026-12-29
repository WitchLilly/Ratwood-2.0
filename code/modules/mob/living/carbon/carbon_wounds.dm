/mob/living/carbon/get_embedded_objects()
	. = ..()
	for(var/obj/item/bodypart/bodypart as anything in bodyparts)
		if(!length(bodypart.embedded_objects))
			continue
		. += bodypart.embedded_objects

#define EMBEDDED_LEG_ARROW_SLOWDOWN 0.5
#define EMBEDDED_LEG_ARROW_SLOWDOWN_MAX 1.5

/// Arrows lodged in the legs slow us down until they're pulled out.
/mob/living/carbon/proc/update_embedded_leg_slowdown()
	var/arrows = 0
	for(var/obj/item/bodypart/bodypart as anything in bodyparts)
		if(!(bodypart.body_zone in list(BODY_ZONE_L_LEG, BODY_ZONE_R_LEG, BODY_ZONE_TAUR)))
			continue
		for(var/obj/item/embedded as anything in bodypart.embedded_objects)
			if(istype(embedded, /obj/item/ammo_casing/caseless/rogue/arrow))
				arrows++
	if(!arrows)
		remove_movespeed_modifier(MOVESPEED_ID_EMBEDDED_LEG_ARROWS)
		return
	var/slowdown = min(arrows * EMBEDDED_LEG_ARROW_SLOWDOWN, EMBEDDED_LEG_ARROW_SLOWDOWN_MAX)
	add_movespeed_modifier(MOVESPEED_ID_EMBEDDED_LEG_ARROWS, update = TRUE, priority = 100, override = TRUE, multiplicative_slowdown = slowdown, movetypes = GROUND)

#undef EMBEDDED_LEG_ARROW_SLOWDOWN
#undef EMBEDDED_LEG_ARROW_SLOWDOWN_MAX

/// Redraws objects lodged in this mob. Only humans draw them.
/mob/living/carbon/proc/update_embedded_arrow_overlays(facing, from_turn = FALSE)
	return

/// Which side of us `origin` lies on, relative to the way we're facing (EMBED_ENTRY_*).
/mob/living/proc/get_embed_entry_side(atom/origin)
	var/from_dir = origin ? get_dir(src, origin) : NONE
	if(!from_dir || (from_dir & dir))
		return EMBED_ENTRY_FRONT
	if(from_dir & REVERSE_DIR(dir))
		return EMBED_ENTRY_BACK
	return (from_dir & turn(dir, 90)) ? EMBED_ENTRY_LEFT : EMBED_ENTRY_RIGHT

/mob/living/carbon/get_wounds()
	. = ..()
	for(var/obj/item/bodypart/bodypart as anything in bodyparts)
		if(!length(bodypart.wounds))
			continue
		. += bodypart.wounds

/// Moves every wound to the matching limb of another body, replacing the wounds already there. Used by shapeshifting.
/mob/living/carbon/proc/transfer_wounds_to(mob/living/carbon/recipient)
	for(var/datum/wound/old_wound as anything in recipient.get_wounds())
		old_wound.bodypart_owner?.remove_wound(old_wound)
	var/list/datum/wound/moving_wounds = get_wounds()
	for(var/datum/wound/wound as anything in moving_wounds)
		var/obj/item/bodypart/new_limb = wound.bodypart_owner && recipient.get_bodypart(wound.bodypart_owner.body_zone)
		if(!new_limb)
			continue
		// Gaining one wound can create another, so ours may already be there
		var/datum/wound/new_wound = new_limb.add_wound(wound.type) || new_limb.has_wound(wound.type, TRUE)
		new_wound?.copy_progress(wound)
	// Kept apart from the loop above, because losing one wound can delete others
	for(var/datum/wound/wound as anything in moving_wounds)
		wound.bodypart_owner?.remove_wound(wound)
