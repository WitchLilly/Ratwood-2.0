/// Black Briar infection. The chest wound is the root that holds the host's state, limb wounds hang off of it.
/datum/wound/black_briar
	name = "umbrosal cordycepsis"
	check_name = span_danger("BLACK BRIAR")
	severity = WOUND_SEVERITY_BIOHAZARD
	whp = null
	bleed_rate = null
	mob_overlay = null
	sleep_healing = 0
	healable_by_miracles = FALSE
	/// Body zones this wound may be applied to. Empty on the base type, so the base can never be applied.
	var/list/body_zones = list()
	/// Infection points gathered so far
	var/infection = 0
	/// Infection points that count as fully infected
	var/max_infection = BRIAR_INFECTION_MAX_LIMB
	/// Current BRIAR_STAGE_* of this limb
	var/stage = BRIAR_STAGE_HIDDEN

/// Limb wounds never call can_apply_to_mob(), so immunity has to be checked here
/datum/wound/black_briar/can_apply_to_bodypart(obj/item/bodypart/affected)
	. = ..()
	if(!.)
		return
	if(!(affected.body_zone in body_zones))
		return FALSE
	return !is_briar_immune(affected.owner)

/// One Briar wound per limb
/datum/wound/black_briar/can_stack_with(datum/wound/other)
	return !istype(other, /datum/wound/black_briar)

/// Runs the infection forward and keeps the stage in step with it
/datum/wound/black_briar/on_life()
	if(QDELETED(src) || QDELETED(owner) || QDELETED(bodypart_owner))
		return FALSE
	. = ..()
	progress_infection()
	refresh_stage()

/// Name shown when the limb is examined
/datum/wound/black_briar/get_visible_name(mob/user)
	// TODO (PR 1): hide this from everyone but skilled medics during the hidden stage
	return ..()

/// Name shown by check_for_injuries()
/datum/wound/black_briar/get_check_name(mob/user)
	// TODO (PR 1): hide this from everyone but skilled medics during the hidden stage
	return ..()

/// Adds one life tick of infection
/datum/wound/black_briar/proc/progress_infection()
	// TODO (PR 1): add (rand(BRIAR_INFECTION_ROLL_MIN, BRIAR_INFECTION_ROLL_MAX) - owner.STAWIL) per second, never below 0.
	// Do nothing while the root's suppression cooldown is running.
	return

/// Infection as a fraction from 0 to 1
/datum/wound/black_briar/proc/get_infection_fraction()
	return infection / max_infection

/// Sets infection from a fraction of the maximum and updates the stage
/datum/wound/black_briar/proc/set_infection_fraction(fraction)
	infection = clamp(fraction, 0, 1) * max_infection
	refresh_stage()

/// Works out the stage from the current infection, and reports any change
/datum/wound/black_briar/proc/refresh_stage()
	var/new_stage = BRIAR_STAGE_HIDDEN
	var/fraction = get_infection_fraction()
	if(fraction >= BRIAR_THRESHOLD_TERMINAL)
		new_stage = BRIAR_STAGE_TERMINAL
	else if(fraction >= BRIAR_THRESHOLD_LATE)
		new_stage = BRIAR_STAGE_LATE
	else if(fraction >= BRIAR_THRESHOLD_MIDDLE)
		new_stage = BRIAR_STAGE_MIDDLE
	else if(fraction >= BRIAR_THRESHOLD_DETECTABLE)
		new_stage = BRIAR_STAGE_DETECTABLE
	if(new_stage == stage)
		return
	var/old_stage = stage
	stage = new_stage
	on_stage_change(old_stage, new_stage)

/// Applies and removes stage effects. Has to handle moving backwards as well, since treatment lowers infection.
/datum/wound/black_briar/proc/on_stage_change(old_stage, new_stage)
	var/new_overlay = (new_stage >= BRIAR_STAGE_LATE) ? "briar" : null
	if(mob_overlay != new_overlay)
		mob_overlay = new_overlay
		owner?.update_damage_overlays()
	// TODO (PR 1): pain, and a black_briar_contact component on the host once sprouted

/// The root of the infection
/datum/wound/black_briar/chest
	body_zones = list(BODY_ZONE_CHEST)
	max_infection = BRIAR_INFECTION_MAX_CHEST
	/// Patron the host followed before the Briar took over. Null while they still follow their own.
	var/datum/patron/original_patron
	/// While this runs, no limb gains infection
	COOLDOWN_DECLARE(suppression)

/// Starts watching for the host's death
/datum/wound/black_briar/chest/on_mob_gain(mob/living/affected)
	. = ..()
	RegisterSignal(affected, COMSIG_LIVING_DEATH, PROC_REF(on_host_death))

/// Losing the root clears every limb and gives the host their god back
/datum/wound/black_briar/chest/on_mob_loss(mob/living/affected)
	. = ..()
	UnregisterSignal(affected, COMSIG_LIVING_DEATH)
	for(var/datum/wound/black_briar/limb_wound in affected.get_wounds())
		if(limb_wound != src)
			qdel(limb_wound)
	restore_patron(affected)

/// Whole-body effects of each stage
/datum/wound/black_briar/chest/on_stage_change(old_stage, new_stage)
	. = ..()
	// TODO (PR 1): coughing, stat loss, limb spread and terminal paralysis.
	// Call take_patron() on reaching BRIAR_STAGE_LATE and restore_patron(owner) on dropping below it.
	// Hold the chest below late and terminal until BRIAR_LIMBS_TO_ADVANCE limbs have caught up.

/// Pauses the whole infection. A shorter pause never cuts a longer one short.
/datum/wound/black_briar/chest/proc/suppress(duration)
	if(COOLDOWN_TIMELEFT(src, suppression) < duration)
		COOLDOWN_START(src, suppression, duration)

/// Swaps the host's patron to the Briar without costing a cleric their spells
/datum/wound/black_briar/chest/proc/take_patron()
	// TODO (PR 1): save original_patron and call set_patron(). Then put the old patron back on
	// devotion.patron and re-add the traits that on_loss() stripped, so the cleric keeps progressing.
	return

/// Gives the host their saved patron back. Takes the mob, because owner is already null when the wound is removed.
/datum/wound/black_briar/chest/proc/restore_patron(mob/living/host)
	// TODO (PR 1): undo everything take_patron() did, then null original_patron
	return

/// A lesser heal landed on the host
/datum/wound/black_briar/chest/proc/on_miracle(mob/living/caster)
	// TODO (PR 2): call this from lesser_heal/cast() in code/modules/spells/roguetown/acolyte/general.dm.
	// Pestra and Dendor: suppress(BRIAR_PAUSE_MIRACLE) and lose BRIAR_MIRACLE_SHIFT, but from the middle stage on
	// never drop below the current stage. Malum: gain BRIAR_MIRACLE_SHIFT. Everyone else: nothing.
	return

/// An Absolver used WEEP on the host
/datum/wound/black_briar/chest/proc/on_weep(mob/living/absolver)
	// TODO (PR 2): call this from psydonlux_tamper/cast() in code/modules/spells/roguetown/oldgod.dm.
	// suppress(BRIAR_PAUSE_WEEP) and take blood from the Absolver. It must count as a success with no other wounds present.
	return

/// One dose of cure reached the host. Late and terminal hosts need a second one.
/datum/wound/black_briar/chest/proc/receive_cure_dose()
	// TODO (PR 2): below the late stage call cure(), otherwise set_infection_fraction(BRIAR_CURE_LATE_REMAINDER)
	return

/// Ends the infection outright
/datum/wound/black_briar/chest/proc/cure()
	qdel(src)

/// Decides whether a death turns the host into a heart
/datum/wound/black_briar/chest/proc/on_host_death(mob/living/source, gibbed)
	SIGNAL_HANDLER
	if(gibbed || stage < BRIAR_STAGE_MIDDLE)
		return
	bloom(source)

/// Turns the dead host into a heart
/datum/wound/black_briar/chest/proc/bloom(mob/living/host)
	// TODO (PR 3): plant a heart on the host's turf through SSblack_briar.plant_heart() and seat the body in it.
	// Do not port Vanderlin's brain_death, it would remove the host from the round for good.
	return

/// Head infection
/datum/wound/black_briar/head
	body_zones = list(BODY_ZONE_HEAD)

/// Arm infection. Disables the arm from the late stage.
/datum/wound/black_briar/arm
	body_zones = list(BODY_ZONE_L_ARM, BODY_ZONE_R_ARM)

/// Leg infection
/datum/wound/black_briar/leg
	body_zones = list(BODY_ZONE_L_LEG, BODY_ZONE_R_LEG)

/// Any infected limb needs a root, so make one if the chest is clean
/datum/wound/black_briar/on_mob_gain(mob/living/affected)
	. = ..()
	if(bodypart_owner?.body_zone == BODY_ZONE_CHEST || get_briar_root(affected))
		return
	var/obj/item/bodypart/chest = affected.get_bodypart(BODY_ZONE_CHEST)
	chest?.add_wound(/datum/wound/black_briar/chest, TRUE)

/// Returns the chest wound that drives a mob's infection, or null if they are clean
/proc/get_briar_root(mob/living/host)
	return host?.has_wound(/datum/wound/black_briar/chest)

/// Returns the Briar wound type for a body zone, precise or not
/proc/get_briar_wound_type(def_zone)
	switch(check_zone(def_zone))
		if(BODY_ZONE_HEAD)
			return /datum/wound/black_briar/head
		if(BODY_ZONE_CHEST)
			return /datum/wound/black_briar/chest
		if(BODY_ZONE_L_ARM, BODY_ZONE_R_ARM)
			return /datum/wound/black_briar/arm
		if(BODY_ZONE_L_LEG, BODY_ZONE_R_LEG)
			return /datum/wound/black_briar/leg

/// Vampires, werewolves, the undead, constructs and the toxin immune cannot host the Briar
/proc/is_briar_immune(mob/living/target)
	if(!iscarbon(target))
		return TRUE
	if(target.construct || (target.mob_biotypes & MOB_UNDEAD) || HAS_TRAIT(target, TRAIT_TOXIMMUNE))
		return TRUE
	var/static/list/immune_antagonists = list(
		/datum/antagonist/vampire,
		/datum/antagonist/werewolf,
		/datum/antagonist/zombie,
		/datum/antagonist/skeleton,
		/datum/antagonist/lich,
	)
	for(var/antagonist_type in immune_antagonists)
		if(target.mind?.has_antag_datum(antagonist_type))
			return TRUE
	return FALSE
