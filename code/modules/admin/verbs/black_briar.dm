/// Clears the Briar off the map, and optionally out of every host
/client/proc/black_briar_purge()
	set category = "Game Master.Misc"
	set name = "Black Briar: Purge"

	if(!check_rights(R_FUN))
		return
	var/choice = tgui_alert(usr, "Remove all [length(SSblack_briar.hearts)] hearts and [SSblack_briar.thorn_count] thorns?", "Purge Black Briar", list("Growths Only", "Growths and Cure Hosts", "Cancel"))
	if(!choice || choice == "Cancel")
		return
	SSblack_briar.purge()
	var/cured = (choice == "Growths and Cure Hosts") ? SSblack_briar.cure_all() : 0
	message_admins(span_adminnotice("[key_name_admin(usr)] purged the Black Briar and cured [cured] hosts."))
	log_admin("[key_name(usr)] purged the Black Briar and cured [cured] hosts.")

/// Stops or resumes thorn growth without removing anything
/client/proc/black_briar_toggle_growth()
	set category = "Game Master.Misc"
	set name = "Black Briar: Toggle Growth"

	if(!check_rights(R_FUN))
		return
	SSblack_briar.growth_paused = !SSblack_briar.growth_paused
	var/action = SSblack_briar.growth_paused ? "paused" : "resumed"
	message_admins(span_adminnotice("[key_name_admin(usr)] [action] Black Briar growth."))
	log_admin("[key_name(usr)] [action] Black Briar growth.")

/// Plants a heart where the admin is standing
/client/proc/black_briar_plant_heart()
	set category = "Game Master.Misc"
	set name = "Black Briar: Plant Heart"

	if(!check_rights(R_FUN))
		return
	SSblack_briar.plant_heart(get_turf(usr), "admin [key_name(usr)]")

/// Infects someone at a chosen stage, or moves an infected host to it
/client/proc/black_briar_infect(mob/living/carbon/target as mob in GLOB.mob_living_list)
	set category = "Game Master.Misc"
	set name = "Black Briar: Infect"

	if(!check_rights(R_FUN))
		return
	if(is_briar_immune(target))
		to_chat(usr, span_warning("[target] cannot host the Briar."))
		return
	var/static/list/stages = list(
		"Hidden" = 0,
		"Detectable" = BRIAR_THRESHOLD_DETECTABLE,
		"Middle" = BRIAR_THRESHOLD_MIDDLE,
		"Late" = BRIAR_THRESHOLD_LATE,
		"Terminal" = BRIAR_THRESHOLD_TERMINAL,
	)
	var/choice = tgui_input_list(usr, "Which stage should [target] be at?", "Infect with Black Briar", stages)
	if(!choice || QDELETED(target))
		return
	var/obj/item/bodypart/chest = target.get_bodypart(BODY_ZONE_CHEST)
	var/datum/wound/black_briar/chest/root = get_briar_root(target) || chest?.add_wound(/datum/wound/black_briar/chest, TRUE)
	if(!root)
		to_chat(usr, span_warning("The Briar did not take hold in [target]."))
		return
	root.set_infection_fraction(stages[choice])
	message_admins(span_adminnotice("[key_name_admin(usr)] set [key_name_admin(target)]'s Black Briar infection to [choice]."))
	log_admin("[key_name(usr)] set [key_name(target)]'s Black Briar infection to [choice] at [AREACOORD(target)].")

/// Cures one person and gives them their patron back
/client/proc/black_briar_cure(mob/living/carbon/target as mob in GLOB.mob_living_list)
	set category = "Game Master.Misc"
	set name = "Black Briar: Cure"

	if(!check_rights(R_FUN))
		return
	var/datum/wound/black_briar/chest/root = get_briar_root(target)
	if(!root)
		to_chat(usr, span_warning("[target] is not infected."))
		return
	root.cure()
	message_admins(span_adminnotice("[key_name_admin(usr)] cured [key_name_admin(target)] of the Black Briar."))
	log_admin("[key_name(usr)] cured [key_name(target)] of the Black Briar at [AREACOORD(target)].")
