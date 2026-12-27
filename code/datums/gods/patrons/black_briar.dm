/// Patron forced onto late stage hosts. Set and cleared by the chest wound, never picked by a player.
/datum/patron/black_briar
	name = "The Black Briar"
	domain = "The Black Briar"
	desc = "The Briar is not worshipped, it is joined. Its roots knot the minds of the afflicted into a single Gestalt."
	worshippers = "The Gestalt"
	virtues = "Beauty of the Umbral Rosa"
	sins = "Denying Your Beauty, Resisting the Gestalt"
	associated_faith = /datum/faith/black_briar
	preference_accessible = FALSE
	undead_hater = FALSE
	confess_lines = list(
		"WE ARE BEAUTIFUL!",
		"LISTEN TO OUR SONG!",
		"CUT MY FLESH SO I MAY SPROUT!",
		"OH NOC, SWEET NOC, YOUR GAZE IS THE NECTAR IN WHICH I DRINK!",
	)
