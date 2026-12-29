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
	/// Pain at the terminal stage. Earlier stages hurt a share of this.
	var/max_pain = BRIAR_PAIN_LIMB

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

/// Keeps the infection when a shapeshifter changes bodies
/datum/wound/black_briar/copy_progress(datum/wound/black_briar/old_wound)
	infection = old_wound.infection
	refresh_stage()

/// Runs the infection forward and keeps the stage in step with it
/datum/wound/black_briar/on_life()
	if(QDELETED(src) || QDELETED(owner) || QDELETED(bodypart_owner))
		return FALSE
	. = ..()
	progress_infection()
	refresh_stage()

/// Name shown when the limb is examined
/datum/wound/black_briar/get_visible_name(mob/user)
	if(!can_be_noticed_by(user))
		return
	return ..()

/// Name shown by check_for_injuries()
/datum/wound/black_briar/get_check_name(mob/user)
	if(!can_be_noticed_by(user))
		return
	return ..()

/// Whether someone examining the limb recognizes the infection. Only skilled medics can during the hidden stage.
/datum/wound/black_briar/proc/can_be_noticed_by(mob/user)
	return stage > BRIAR_STAGE_HIDDEN || isobserver(user) || user?.get_skill_level(/datum/skill/misc/medicine) >= BRIAR_MEDIC_SKILL

/// Adds one life tick of infection
/datum/wound/black_briar/proc/progress_infection()
	var/datum/wound/black_briar/chest/root = get_briar_root(owner)
	if(!root || !COOLDOWN_FINISHED(root, suppression) || is_briar_immune(owner))
		return
	var/seconds = SSmobs.wait * 0.1
	if(!owner.client)
		seconds *= 3 // Wounds on clientless carbons only tick every third life tick
	var/gained = max(rand(BRIAR_INFECTION_ROLL_MIN, BRIAR_INFECTION_ROLL_MAX) - owner.STAWIL, 0) * seconds
	infection = min(infection + gained, max(infection, get_infection_cap()))

/// Most infection this limb may reach by itself right now
/datum/wound/black_briar/proc/get_infection_cap()
	return max_infection

/// Infection as a fraction from 0 to 1
/datum/wound/black_briar/proc/get_infection_fraction()
	return infection / max_infection

/// Sets infection from a fraction of the maximum and updates the stage
/datum/wound/black_briar/proc/set_infection_fraction(fraction)
	infection = clamp(fraction, 0, 1) * max_infection
	refresh_stage()

/// Moves infection by a fraction of the maximum. Gains stop at the usual cap. Losses never undo a stage from the middle one on.
/datum/wound/black_briar/proc/shift_infection(fraction)
	var/shifted = infection + fraction * max_infection
	if(fraction > 0)
		infection = min(shifted, max(infection, get_infection_cap()))
	else
		infection = max(shifted, get_stage_floor() * max_infection)
	refresh_stage()

/// Lowest fraction of infection that miracles can bring this limb down to
/datum/wound/black_briar/proc/get_stage_floor()
	switch(stage)
		if(BRIAR_STAGE_MIDDLE)
			return BRIAR_THRESHOLD_MIDDLE
		if(BRIAR_STAGE_LATE)
			return BRIAR_THRESHOLD_LATE
		if(BRIAR_STAGE_TERMINAL)
			return BRIAR_THRESHOLD_TERMINAL
	return 0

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
	woundpain = round(max_pain * new_stage / BRIAR_STAGE_TERMINAL)
	owner?.mark_pain_hud_dirty()
	if(new_stage >= BRIAR_STAGE_LATE)
		owner?.LoadComponent(/datum/component/black_briar_contact)

/// The root of the infection
/datum/wound/black_briar/chest
	body_zones = list(BODY_ZONE_CHEST)
	max_infection = BRIAR_INFECTION_MAX_CHEST
	max_pain = BRIAR_PAIN_CHEST
	/// Patron the host followed before the Briar took over. Null while they still follow their own.
	var/datum/patron/original_patron
	/// Whether a late host has had their first dose of cure. The next one cures them, whatever the stage.
	var/cure_started = FALSE
	/// While this runs, no limb gains infection
	COOLDOWN_DECLARE(suppression)
	/// While this runs, the infection cannot spread to another limb
	COOLDOWN_DECLARE(spread_cooldown)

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
	qdel(affected.GetComponent(/datum/component/black_briar_contact))
	apply_stage_effects(affected, BRIAR_STAGE_HIDDEN)
	restore_patron(affected)

/// Carries the running cooldowns over along with the infection
/datum/wound/black_briar/chest/copy_progress(datum/wound/black_briar/chest/old_wound)
	COOLDOWN_START(src, suppression, COOLDOWN_TIMELEFT(old_wound, suppression))
	COOLDOWN_START(src, spread_cooldown, COOLDOWN_TIMELEFT(old_wound, spread_cooldown))
	cure_started = old_wound.cure_started
	return ..()

/// Rolls symptoms after the infection has moved. A host whose body can no longer carry the Briar loses it.
/datum/wound/black_briar/chest/on_life()
	. = ..()
	if(QDELETED(src) || QDELETED(owner))
		return
	if(is_briar_proof(owner))
		cure()
		return
	handle_symptoms()

/// Holds the chest just short of the late and terminal stages until enough limbs have caught up
/datum/wound/black_briar/chest/get_infection_cap()
	if(stage >= BRIAR_STAGE_TERMINAL)
		return max_infection
	var/entering_terminal = (stage == BRIAR_STAGE_LATE)
	var/needed_stage = entering_terminal ? BRIAR_STAGE_LATE : BRIAR_STAGE_MIDDLE
	var/limbs = 0
	var/limbs_caught_up = 0
	var/mob/living/carbon/host = owner
	for(var/obj/item/bodypart/limb as anything in host.bodyparts)
		if(limb == bodypart_owner || !limb.is_organic_limb())
			continue
		limbs++
		var/datum/wound/black_briar/limb_wound = limb.has_wound(/datum/wound/black_briar)
		if(limb_wound?.stage >= needed_stage)
			limbs_caught_up++
	// Hosts with too few limbs left to spread to are not kept waiting
	if(limbs <= BRIAR_LIMBS_TO_ADVANCE || limbs_caught_up >= BRIAR_LIMBS_TO_ADVANCE)
		return max_infection
	return max_infection * (entering_terminal ? BRIAR_THRESHOLD_TERMINAL : BRIAR_THRESHOLD_LATE) - 1

/// Whole-body effects of each stage
/datum/wound/black_briar/chest/on_stage_change(old_stage, new_stage)
	. = ..()
	if(!owner)
		return
	apply_stage_effects(owner, new_stage)
	if(new_stage >= BRIAR_STAGE_LATE)
		take_patron()
	else
		restore_patron(owner)
	if(new_stage < old_stage)
		to_chat(owner, span_notice("The thing in my chest loosens its grip."))
		return
	switch(new_stage)
		if(BRIAR_STAGE_DETECTABLE)
			to_chat(owner, span_warning("Something is growing beneath my skin. It hurts."))
		if(BRIAR_STAGE_MIDDLE)
			to_chat(owner, span_danger("Roots knot around my lungs. Every breath catches on them."))
			to_chat(owner, span_boldnotice("(If you die now, your body will bloom into a new heart. Being infected is not a license to grief or to spread the Briar in mass without roleplay."))
		if(BRIAR_STAGE_LATE)
			to_chat(owner, span_userdanger("Thorns split my skin, and a chorus of voices calls me beautiful."))
		if(BRIAR_STAGE_TERMINAL)
			to_chat(owner, span_userdanger("The roots reach my spine. I cannot move."))

/// Gives the host the stat loss and stress of a stage, and takes away what no longer fits.
/// Takes the mob, because owner is already null when the wound is removed.
/datum/wound/black_briar/chest/proc/apply_stage_effects(mob/living/host, new_stage)
	if(new_stage >= BRIAR_STAGE_MIDDLE)
		host.apply_status_effect(/datum/status_effect/debuff/black_briar)
	else
		host.remove_status_effect(/datum/status_effect/debuff/black_briar)
	if(new_stage >= BRIAR_STAGE_LATE)
		host.apply_status_effect(/datum/status_effect/debuff/black_briar/late)
	else
		host.remove_status_effect(/datum/status_effect/debuff/black_briar/late)
	host.remove_stress_list(list(/datum/stressevent/black_briar, /datum/stressevent/black_briar_late))
	if(new_stage >= BRIAR_STAGE_LATE)
		host.add_stress(/datum/stressevent/black_briar_late)
	else if(new_stage >= BRIAR_STAGE_MIDDLE)
		host.add_stress(/datum/stressevent/black_briar)

/// Rolls one life tick of symptoms for the current stage
/datum/wound/black_briar/chest/proc/handle_symptoms()
	if(stage >= BRIAR_STAGE_MIDDLE)
		try_spread()
	if(stage == BRIAR_STAGE_TERMINAL)
		owner.Paralyze(5 SECONDS, ignore_canstun = TRUE)
		if(prob(BRIAR_TERMINAL_SCREAM_CHANCE))
			owner.emote("scream", forced = TRUE)
		if(COOLDOWN_FINISHED(src, suppression) && prob(BRIAR_TERMINAL_DEATH_CHANCE))
			owner.visible_message(span_danger("Black roots close around [owner]'s throat!"), span_userdanger("The roots close around my throat."))
			owner.death()
		return
	if(owner.stat != CONSCIOUS)
		return
	switch(stage)
		if(BRIAR_STAGE_HIDDEN)
			if(prob(BRIAR_HIDDEN_TELL_CHANCE))
				owner.emote(pick("yawn", "cough"), forced = TRUE)
		if(BRIAR_STAGE_DETECTABLE)
			if(prob(BRIAR_COUGH_CHANCE))
				owner.emote("cough", forced = TRUE)
		else
			if(prob(BRIAR_COUGH_CHANCE_MIDDLE))
				cough()

/// Coughs, and sometimes doubles over in a fit
/datum/wound/black_briar/chest/proc/cough()
	owner.emote("cough", forced = TRUE)
	if(!prob(BRIAR_COUGH_FIT_CHANCE))
		return
	owner.visible_message(span_warning("[owner] doubles over in a coughing fit!"), span_warning("I cannot stop coughing!"))
	owner.Immobilize(2 SECONDS)
	if(prob(BRIAR_COUGH_DROP_CHANCE))
		owner.drop_all_held_items()

/// Rolls to infect one clean limb
/datum/wound/black_briar/chest/proc/try_spread()
	if(!COOLDOWN_FINISHED(src, suppression) || !COOLDOWN_FINISHED(src, spread_cooldown) || !prob(BRIAR_SPREAD_CHANCE))
		return
	var/mob/living/carbon/host = owner
	var/list/clean_limbs = list()
	for(var/obj/item/bodypart/limb as anything in host.bodyparts)
		if(limb.is_organic_limb() && !limb.has_wound(/datum/wound/black_briar))
			clean_limbs += limb
	if(!length(clean_limbs))
		return
	var/obj/item/bodypart/new_limb = pick(clean_limbs)
	new_limb.add_wound(get_briar_wound_type(new_limb.body_zone), TRUE)
	COOLDOWN_START(src, spread_cooldown, BRIAR_SPREAD_COOLDOWN)

/// Pauses the whole infection. A shorter pause never cuts a longer one short.
/datum/wound/black_briar/chest/proc/suppress(duration)
	if(COOLDOWN_TIMELEFT(src, suppression) < duration)
		COOLDOWN_START(src, suppression, duration)

/// Swaps the host's patron to the Briar without costing a cleric their spells
/datum/wound/black_briar/chest/proc/take_patron()
	if(original_patron || istype(owner.patron, /datum/patron/black_briar))
		return
	original_patron = owner.patron
	owner.set_patron(/datum/patron/black_briar)
	if(!original_patron)
		return
	// The swap strips everything the old god granted, so grant it again
	original_patron.on_gain(owner)
	var/mob/living/carbon/human/cleric = owner
	if(ishuman(cleric) && cleric.devotion)
		cleric.devotion.patron = original_patron

/// Gives the host their saved patron back. Takes the mob, because owner is already null when the wound is removed.
/datum/wound/black_briar/chest/proc/restore_patron(mob/living/host)
	if(!original_patron)
		return
	var/datum/patron/saved_patron = original_patron
	original_patron = null
	// take_patron() granted these a second time, so clear them before anything grants them again
	saved_patron.on_loss(host)
	if(istype(host.patron, /datum/patron/black_briar))
		host.set_patron(saved_patron)
	else // Someone converted the host while they were infected, so the new god stays
		host.patron?.on_gain(host)

/// A healing miracle landed on the host. Pestra and Dendor stall the Briar, Malum's heat feeds it, other gods do nothing.
/datum/wound/black_briar/chest/proc/on_miracle(mob/living/caster)
	var/datum/patron/caster_patron = caster.get_true_patron()
	var/feeds_briar = istype(caster_patron, /datum/patron/divine/malum)
	if(!feeds_briar && !istype(caster_patron, /datum/patron/divine/pestra) && !istype(caster_patron, /datum/patron/divine/dendor))
		return
	if(!feeds_briar)
		suppress(BRIAR_PAUSE_MIRACLE)
	for(var/datum/wound/black_briar/infected_limb in owner.get_wounds())
		infected_limb.shift_infection(feeds_briar ? BRIAR_MIRACLE_SHIFT : -BRIAR_MIRACLE_SHIFT)
	// Neither side should learn of a hidden infection from this
	if(stage > BRIAR_STAGE_HIDDEN)
		to_chat(owner, feeds_briar ? span_danger("The roots in my chest drink in the heat and swell!") : span_notice("The roots in my chest shrink back and lie still."))
	if(can_be_noticed_by(caster))
		to_chat(caster, feeds_briar ? span_danger("The Black Briar in [owner] swells with the heat of my miracle!") : span_notice("The Black Briar in [owner] recoils from my miracle. It will lie still for a while."))

/// An Absolver used WEEP on the host. Returns TRUE if it paused the infection, which costs them blood.
/datum/wound/black_briar/chest/proc/on_weep(mob/living/absolver)
	// Weeping for ordinary wounds should not bleed the Absolver again while the last pause is still fresh
	if(COOLDOWN_TIMELEFT(src, suppression) > BRIAR_PAUSE_WEEP * 0.5)
		to_chat(absolver, span_notice("The Black Briar in [owner] already lies still."))
		return FALSE
	suppress(BRIAR_PAUSE_WEEP)
	absolver.adjust_blood_volume(-BRIAR_WEEP_BLOOD)
	absolver.visible_message(span_warning("Blood beads from [absolver]'s skin and sinks into [owner]'s chest!"), span_warning("The Black Briar in [owner] will not come to me, but it drinks my blood and lies still."))
	to_chat(owner, span_notice("The thing in my chest drinks its fill and lies still."))
	return TRUE

/// One dose of cure reached the host. Late and terminal hosts need a second one.
/datum/wound/black_briar/chest/proc/receive_cure_dose()
	if(stage < BRIAR_STAGE_LATE || cure_started)
		cure_by_treatment()
		return
	cure_started = TRUE
	for(var/datum/wound/black_briar/infected_limb in owner.get_wounds())
		if(infected_limb.get_infection_fraction() > BRIAR_CURE_LATE_REMAINDER)
			infected_limb.set_infection_fraction(BRIAR_CURE_LATE_REMAINDER)
	to_chat(owner, span_warning("The thorns crumble from my skin, but the root still lives. I need another dose."))

/// Cures the host through play, so they are told and it is logged
/datum/wound/black_briar/chest/proc/cure_by_treatment()
	log_game("BLACK BRIAR: [key_name(owner)] cured at [AREACOORD(owner)]")
	to_chat(owner, span_nicegreen("The roots in my chest wither away. I can breathe again."))
	cure()

/// Ends the infection outright
/datum/wound/black_briar/chest/proc/cure()
	qdel(src)

/// Decides whether a death turns the host into a heart
/datum/wound/black_briar/chest/proc/on_host_death(mob/living/source, gibbed)
	SIGNAL_HANDLER
	if(gibbed || stage < BRIAR_STAGE_MIDDLE || is_briar_proof(source))
		return
	if(!source.mind?.key) // Only players bloom, so nobody can farm hearts out of NPCs
		return
	source.visible_message(span_danger("Something writhes beneath the skin of [source]'s chest..."))
	// The wait also lets death() finish before the body is moved. Losing the wound cancels it.
	addtimer(CALLBACK(src, PROC_REF(bloom)), BRIAR_BLOOM_DELAY, TIMER_UNIQUE)

/// Turns the dead host into a heart that holds their body until it is destroyed
/datum/wound/black_briar/chest/proc/bloom()
	if(owner?.stat != DEAD || istype(owner.loc, /obj/structure/black_briar/heart))
		return
	var/obj/structure/black_briar/heart/heart = SSblack_briar.plant_heart(get_turf(owner), "bloom of [key_name(owner)][get_briar_suspects(owner)]")
	if(!heart)
		return
	heart.dormancy = BRIAR_BLOOM_DORMANCY
	owner.visible_message(span_userdanger("Black roots burst from [owner]'s chest and swallow the body whole!"), span_userdanger("I bloom. The roots hold what is left of me, until someone cuts them away."))
	playsound(heart, 'sound/combat/gib (1).ogg', 80, TRUE)
	heart.hold_host(owner)

/// Head infection
/datum/wound/black_briar/head
	body_zones = list(BODY_ZONE_HEAD)

/// Arm infection. Disables the arm from the late stage.
/datum/wound/black_briar/arm
	body_zones = list(BODY_ZONE_L_ARM, BODY_ZONE_R_ARM)

/// The arm fails once thorns sprout
/datum/wound/black_briar/arm/on_stage_change(old_stage, new_stage)
	. = ..()
	disabling = (new_stage >= BRIAR_STAGE_LATE)
	bodypart_owner?.update_disabled()

/// Leg infection
/datum/wound/black_briar/leg
	body_zones = list(BODY_ZONE_L_LEG, BODY_ZONE_R_LEG, BODY_ZONE_TAUR)

/// Any infected limb needs a root, so make one if the chest is clean
/datum/wound/black_briar/on_mob_gain(mob/living/affected)
	. = ..()
	if(bodypart_owner?.body_zone == BODY_ZONE_CHEST || get_briar_root(affected))
		return
	var/obj/item/bodypart/chest = affected.get_bodypart(BODY_ZONE_CHEST)
	if(!chest?.add_wound(/datum/wound/black_briar/chest, TRUE))
		qdel(src) // An infected limb was sewn onto someone who cannot host the Briar

/// Returns the chest wound that drives a mob's infection, or null if they are clean
/proc/get_briar_root(mob/living/host)
	return host?.has_wound(/datum/wound/black_briar/chest)

/// Lists who else may have had a hand in an infection or a death, for the logs
/proc/get_briar_suspects(mob/living/victim)
	. = ""
	if(victim.pulledby)
		. += ", dragged by [key_name(victim.pulledby)]"
	if(victim.lastattackerckey)
		. += ", last attacked by [victim.lastattackerckey]"

/// Returns the Briar wound type for a body zone, precise or not
/proc/get_briar_wound_type(def_zone)
	switch(check_zone(def_zone))
		if(BODY_ZONE_HEAD)
			return /datum/wound/black_briar/head
		if(BODY_ZONE_CHEST)
			return /datum/wound/black_briar/chest
		if(BODY_ZONE_L_ARM, BODY_ZONE_R_ARM)
			return /datum/wound/black_briar/arm
		if(BODY_ZONE_L_LEG, BODY_ZONE_R_LEG, BODY_ZONE_TAUR)
			return /datum/wound/black_briar/leg

/// Vampires, werewolves, the undead, constructs and the toxin immune cannot host the Briar
/proc/is_briar_immune(mob/living/target)
	return HAS_TRAIT(target, TRAIT_TOXIMMUNE) || is_briar_proof(target)

/// The part of immunity that comes from what the target is. Toxin immunity can be temporary, so it only pauses the
/// infection, but becoming one of these ends it.
/proc/is_briar_proof(mob/living/target)
	if(!iscarbon(target) || target.construct || (target.mob_biotypes & MOB_UNDEAD))
		return TRUE
	var/static/list/immune_antagonists = list(
		/datum/antagonist/vampire,
		/datum/antagonist/werewolf,
		/datum/antagonist/skeleton,
		/datum/antagonist/lich,
	)
	// Anyone who dies outside town carries a dormant deadite datum, so only those who have risen count
	var/datum/antagonist/zombie/deadite = target.mind?.has_antag_datum(/datum/antagonist/zombie)
	if(deadite && deadite.has_turned) // has_antag_datum() returns FALSE, not null, when there is none
		return TRUE
	for(var/antagonist_type in immune_antagonists)
		if(target.mind?.has_antag_datum(antagonist_type))
			return TRUE
	return FALSE
