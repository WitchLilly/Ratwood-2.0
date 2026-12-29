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
	/// How many of those are in town. Only these count toward the warnings.
	var/town_thorn_count = 0
	/// Thorns that no heart grew, which can only come from admins
	var/list/obj/structure/black_briar/thorns/wild_thorns = list()
	/// Highest BRIAR_WARNING_* already announced
	var/last_warning = 0
	/// Players infected within the last BRIAR_ALERT_WINDOW
	var/recent_infections = 0
	/// While this runs, admins are not alerted about another cluster of infections
	COOLDOWN_DECLARE(alert_cooldown)
	/// Admin toggle that stops new thorns without removing anything
	var/growth_paused = FALSE

/// Shows heart and thorn counts in the MC tab
/datum/controller/subsystem/black_briar/stat_entry(msg)
	return ..("H:[length(hearts)] T:[thorn_count] Town:[town_thorn_count][growth_paused ? " PAUSED" : ""]")

/// Ages and grows each heart until the budget or the tick runs out
/datum/controller/subsystem/black_briar/fire(resumed = FALSE)
	if(growth_paused)
		return
	if(!resumed)
		currentrun = shuffle(hearts) // So a spent budget does not always starve the same ones
		growth_budget = BRIAR_GROWTH_BUDGET
	while(length(currentrun))
		var/obj/structure/black_briar/heart/heart = currentrun[length(currentrun)]
		currentrun.len--
		if(!QDELETED(heart))
			if(heart.dormancy > 0)
				heart.dormancy -= wait
			else
				heart.age += wait
				growth_budget -= heart.grow(wait, growth_budget)
		if(MC_TICK_CHECK)
			return
	check_warnings()

/// Warns the town once at each thorn threshold. Clearing every thorn in town lets the warnings play again.
/datum/controller/subsystem/black_briar/proc/check_warnings()
	if(!town_thorn_count)
		last_warning = 0
		return
	if(town_thorn_count >= BRIAR_WARNING_OVERRUN && last_warning < BRIAR_WARNING_OVERRUN)
		last_warning = BRIAR_WARNING_OVERRUN
		priority_announce("Black thorns choke the streets and climb the walls. If its hearts are not cut down, the Black Briar will have the town.", "The Briar Overruns Us", 'sound/misc/evilevent.ogg')
	else if(town_thorn_count >= BRIAR_WARNING_ROOTED && last_warning < BRIAR_WARNING_ROOTED)
		last_warning = BRIAR_WARNING_ROOTED
		priority_announce("Black thorns and pale rosas are spreading through the town. The Black Briar has taken root. Keep your skin covered, and find its heart.", "The Black Briar", 'sound/misc/evilevent.ogg')

/// Counts a newly infected player, and alerts the admins when several fall within a short time
/datum/controller/subsystem/black_briar/proc/note_infection(mob/living/victim, cause)
	recent_infections++
	addtimer(CALLBACK(src, PROC_REF(forget_infection)), BRIAR_ALERT_WINDOW)
	if(recent_infections < BRIAR_ALERT_INFECTIONS || !COOLDOWN_FINISHED(src, alert_cooldown))
		return
	COOLDOWN_START(src, alert_cooldown, BRIAR_ALERT_WINDOW)
	message_admins("BLACK BRIAR has infected [recent_infections] players within [DisplayTimeText(BRIAR_ALERT_WINDOW)]. Latest: [ADMIN_LOOKUPFLW(victim)] at [ADMIN_VERBOSEJMP(victim)], cause: [cause]")

/// Drops an infection from the count once it is old enough
/datum/controller/subsystem/black_briar/proc/forget_infection()
	recent_infections--

/// Plants a heart and logs it. Every heart should come through here so deliberate spreading can be reviewed.
/datum/controller/subsystem/black_briar/proc/plant_heart(turf/location, cause)
	if(!isturf(location))
		return
	var/obj/structure/black_briar/heart/heart = new(location)
	heart.cause = cause
	log_game("BLACK BRIAR: heart planted at [AREACOORD(location)], cause: [cause]")
	message_admins("BLACK BRIAR heart planted at [ADMIN_VERBOSEJMP(location)], cause: [cause]")
	return heart

/// Removes every heart and thorn, freeing any bodies inside
/datum/controller/subsystem/black_briar/proc/purge()
	for(var/obj/structure/black_briar/heart/heart as anything in hearts.Copy())
		qdel(heart)
	for(var/obj/structure/black_briar/thorns/patch as anything in wild_thorns.Copy())
		qdel(patch)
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
