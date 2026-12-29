/// Lets whatever it is attached to spread the Black Briar by touch. Used by thorns, hearts and sprouted hosts.
/datum/component/black_briar_contact
	/// Whether walking over the parent counts as contact
	var/infects_on_cross
	/// Whether touching the parent with a bare hand counts as contact
	var/infects_on_touch

/// Sets which kinds of contact count
/datum/component/black_briar_contact/Initialize(infects_on_cross = FALSE, infects_on_touch = TRUE)
	if(!isatom(parent))
		return COMPONENT_INCOMPATIBLE
	src.infects_on_cross = infects_on_cross
	src.infects_on_touch = infects_on_touch

/// Hooks up the contact signals
/datum/component/black_briar_contact/RegisterWithParent()
	if(infects_on_cross)
		RegisterSignal(parent, COMSIG_MOVABLE_CROSSED, PROC_REF(on_crossed))
	if(infects_on_touch)
		RegisterSignal(parent, COMSIG_ATOM_ATTACK_HAND, PROC_REF(on_touched))
		RegisterSignal(parent, COMSIG_LIVING_LIMB_GRABBED, PROC_REF(on_limb_grabbed))

/// Drops the contact signals
/datum/component/black_briar_contact/UnregisterFromParent()
	UnregisterSignal(parent, list(COMSIG_MOVABLE_CROSSED, COMSIG_ATOM_ATTACK_HAND, COMSIG_LIVING_LIMB_GRABBED))

/// Something walked over the parent
/datum/component/black_briar_contact/proc/on_crossed(datum/source, mob/living/carbon/crosser)
	SIGNAL_HANDLER
	if(!iscarbon(crosser) || crosser.throwing || crosser.buckled || (crosser.movement_type & (FLYING|FLOATING)))
		return
	if(crosser.mobility_flags & MOBILITY_STAND)
		attempt_infection(crosser, pick(BODY_ZONE_PRECISE_L_FOOT, BODY_ZONE_PRECISE_R_FOOT))
		return
	var/obj/item/bodypart/limb = pick(crosser.bodyparts)
	attempt_infection(crosser, limb.body_zone)

/// Someone touched the parent with their hand
/datum/component/black_briar_contact/proc/on_touched(datum/source, mob/living/toucher)
	SIGNAL_HANDLER
	if(!iscarbon(toucher))
		return
	infect_active_hand(toucher)

/// Someone grabbed the host. Only sprouted limbs have thorns to catch on.
/datum/component/black_briar_contact/proc/on_limb_grabbed(mob/living/source, mob/living/grabber, def_zone)
	SIGNAL_HANDLER
	if(grabber == source || !iscarbon(grabber))
		return
	var/obj/item/bodypart/limb = source.get_bodypart(check_zone(def_zone))
	var/datum/wound/black_briar/limb_wound = limb?.has_wound(/datum/wound/black_briar)
	if(limb_wound?.stage >= BRIAR_STAGE_LATE)
		infect_active_hand(grabber)

/// Contact through whichever hand is in use
/datum/component/black_briar_contact/proc/infect_active_hand(mob/living/carbon/toucher)
	attempt_infection(toucher, (toucher.active_hand_index % 2) ? BODY_ZONE_PRECISE_L_HAND : BODY_ZONE_PRECISE_R_HAND)

/// Rolls to infect one limb after an unprotected contact. Returns TRUE if it took hold.
/datum/component/black_briar_contact/proc/attempt_infection(mob/living/carbon/target, def_zone)
	var/obj/item/bodypart/limb = target.get_bodypart(check_zone(def_zone))
	if(!limb || target.stat == DEAD || is_protected(target, def_zone))
		return FALSE
	to_chat(target, span_warning("Black thorns bite into my [limb.name]!"))
	var/newly_infected = !get_briar_root(target)
	if(!prob(BRIAR_CONTACT_CHANCE) || !limb.add_wound(get_briar_wound_type(limb.body_zone), TRUE))
		return FALSE
	var/cause = "[get_cause()][get_briar_suspects(target)]"
	log_game("BLACK BRIAR: [key_name(target)] infected in the [limb.name] at [AREACOORD(target)], cause: [cause]")
	if(newly_infected && target.mind?.key)
		SSblack_briar.note_infection(target, cause)
	return TRUE

/// Whether worn armor keeps the thorns out. Does not use getarmor(), because that plays sounds and damages the armor.
/datum/component/black_briar_contact/proc/is_protected(mob/living/carbon/human/target, def_zone)
	if(!ishuman(target))
		return FALSE
	var/obj/item/clothing/best_armor = target.get_best_worn_armor(def_zone, "stab")
	return best_armor?.armor.getRating("stab") >= BRIAR_CONTACT_PROTECTION

/// Who or what is behind this contact, for the logs
/datum/component/black_briar_contact/proc/get_cause()
	if(ismob(parent))
		return "grabbed infected host [key_name(parent)]"
	var/obj/structure/black_briar/heart/heart = parent
	if(istype(parent, /obj/structure/black_briar/thorns))
		var/obj/structure/black_briar/thorns/patch = parent
		heart = patch.heart
	if(istype(heart))
		return "[parent] from a heart planted by [heart.cause]"
	var/atom/source = parent
	return "[source], last touched by [source.fingerprintslast || "nobody"]"
