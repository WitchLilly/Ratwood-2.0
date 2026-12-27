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
