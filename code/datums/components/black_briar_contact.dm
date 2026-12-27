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
	// TODO (PR 1): grabbing a sprouted limb sends no signal yet. Add one and register it here.

/// Drops the contact signals
/datum/component/black_briar_contact/UnregisterFromParent()
	UnregisterSignal(parent, list(COMSIG_MOVABLE_CROSSED, COMSIG_ATOM_ATTACK_HAND))

/// Something walked over the parent
/datum/component/black_briar_contact/proc/on_crossed(datum/source, atom/movable/crosser)
	SIGNAL_HANDLER
	if(!iscarbon(crosser))
		return
	// TODO (PR 1): skip flying and thrown mobs, and let any limb be hit while the target is lying down
	attempt_infection(crosser, pick(BODY_ZONE_PRECISE_L_FOOT, BODY_ZONE_PRECISE_R_FOOT))

/// Someone touched the parent with their hand
/datum/component/black_briar_contact/proc/on_touched(datum/source, mob/living/toucher)
	SIGNAL_HANDLER
	if(!iscarbon(toucher))
		return
	attempt_infection(toucher, (toucher.active_hand_index % 2) ? BODY_ZONE_PRECISE_L_HAND : BODY_ZONE_PRECISE_R_HAND)

/// Rolls to infect one limb after an unprotected contact. Returns TRUE if it took hold.
/datum/component/black_briar_contact/proc/attempt_infection(mob/living/carbon/target, def_zone)
	// TODO (PR 1): block on good gloves and boots. Read the armor through get_best_worn_armor(), because
	// getarmor() plays sounds and damages the armor. Then roll BRIAR_CONTACT_CHANCE, add
	// get_briar_wound_type(def_zone) to the limb, and log who was infected, where, and by what.
	return FALSE
