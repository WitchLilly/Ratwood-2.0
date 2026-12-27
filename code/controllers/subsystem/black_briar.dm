/// Grows every Black Briar heart from one shared budget, so an overrun slows the Briar down instead of the server
SUBSYSTEM_DEF(black_briar)
	name = "Black Briar"
	wait = 10 SECONDS
	priority = FIRE_PRIORITY_SLOW_OBJECTS
	ss_flags = SS_NO_INIT | SS_BACKGROUND
	runlevels = RUNLEVEL_GAME

	/// Every living heart
	var/list/obj/structure/black_briar/heart/hearts = list()
	/// Hearts left to process in this fire
	var/list/currentrun = list()
	/// Thorns still allowed to grow in this fire
	var/growth_budget = 0
	/// How many thorns exist right now
	var/thorn_count = 0
	/// Highest BRIAR_WARNING_* already announced
	var/last_warning = 0
	/// Admin toggle that stops new thorns without removing anything
	var/growth_paused = FALSE

/// Shows heart and thorn counts in the MC tab
/datum/controller/subsystem/black_briar/stat_entry(msg)
	return ..("H:[length(hearts)] T:[thorn_count][growth_paused ? " PAUSED" : ""]")

/// Ages and grows each heart until the budget or the tick runs out
/datum/controller/subsystem/black_briar/fire(resumed = FALSE)
	if(growth_paused)
		return
	if(!resumed)
		currentrun = hearts.Copy()
		growth_budget = BRIAR_GROWTH_BUDGET
	while(length(currentrun))
		// TODO (PR 3): start from a different heart each fire, so a spent budget does not always starve the same ones
		var/obj/structure/black_briar/heart/heart = currentrun[length(currentrun)]
		currentrun.len--
		if(!QDELETED(heart))
			heart.age += wait
			growth_budget -= heart.grow(wait, growth_budget)
		if(MC_TICK_CHECK)
			return
	check_warnings()

/// Warns the town once at each thorn threshold
/datum/controller/subsystem/black_briar/proc/check_warnings()
	// TODO (PR 3): priority_announce() at BRIAR_WARNING_ROOTED and BRIAR_WARNING_OVERRUN, tracked by last_warning
	return

/// Plants a heart and logs it. Every heart should come through here so deliberate spreading can be reviewed.
/datum/controller/subsystem/black_briar/proc/plant_heart(turf/location, cause)
	if(!isturf(location))
		return
	var/obj/structure/black_briar/heart/heart = new(location)
	log_game("BLACK BRIAR: heart planted at [AREACOORD(location)], cause: [cause]")
	message_admins("BLACK BRIAR heart planted at [ADMIN_VERBOSEJMP(location)], cause: [cause]")
	return heart

/// Removes every heart and thorn, freeing any bodies inside
/datum/controller/subsystem/black_briar/proc/purge()
	for(var/obj/structure/black_briar/heart/heart as anything in hearts.Copy())
		qdel(heart)
	// TODO (PR 3): sweep up thorns that have no heart, if anything can ever create them
	last_warning = 0

/// Cures every infected human. Returns how many were cured.
/datum/controller/subsystem/black_briar/proc/cure_all()
	. = 0
	for(var/mob/living/carbon/human/host as anything in GLOB.human_list)
		var/datum/wound/black_briar/chest/root = get_briar_root(host)
		if(!root)
			continue
		root.cure()
		.++
