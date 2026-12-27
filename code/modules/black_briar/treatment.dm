// These are deliberately not /obj/item/alch subtypes. Every subtype of that is rolled as random dungeon loot.

/// Cut from thorns and hearts. Has to be trimmed with a knife before it is any use.
/obj/item/black_briar_rosa
	name = "black briar rosa"
	desc = "A pale rosa edged in blood red, still thick with thorns."
	icon = 'icons/roguetown/items/black_briar.dmi'
	icon_state = "cursedrosa"
	item_state = "cursedrosa"
	mob_overlay_icon = 'icons/roguetown/clothing/onmob/black_briar.dmi'
	slot_flags = ITEM_SLOT_HEAD|ITEM_SLOT_MASK|ITEM_SLOT_MOUTH
	body_parts_covered = NONE
	w_class = WEIGHT_CLASS_TINY
	experimental_inhand = FALSE
	spitoutmouth = FALSE
	muteinmouth = FALSE
	alternate_worn_layer = 8.9 // On top of helmets
	/// Whether it still has thorns that can infect whoever touches it
	var/thorny = TRUE

/// Makes untrimmed rosas infectious to touch
/obj/item/black_briar_rosa/Initialize(mapload)
	. = ..()
	if(thorny)
		AddComponent(/datum/component/black_briar_contact, FALSE, TRUE)

/// Swaps to the mouth sprite when held between the teeth
/obj/item/black_briar_rosa/equipped(mob/living/carbon/human/user, slot)
	. = ..()
	if(slot == SLOT_MOUTH)
		icon_state = "cursedrosa_mouth"
		user.update_inv_mouth()
	else
		icon_state = "cursedrosa"
		user.update_icon()

/// Trims the thorns off with a knife
/obj/item/black_briar_rosa/attackby(obj/item/tool, mob/living/user, params)
	// TODO (PR 2): with a knife, replace this with a trimmed rosa after a short do_after()
	return ..()

/// Safe to handle, and the key ingredient of the cure
/obj/item/black_briar_rosa/trimmed
	name = "trimmed black briar rosa"
	desc = "A pale rosa edged in blood red. The thorns have been cut away."
	thorny = FALSE

/// The only thing that ends an infection
/datum/reagent/black_briar_cure
	name = "Briar-Cure"
	description = "A silver-flecked draught that withers the Black Briar at its root."
	color = "#8d7f9c"
	taste_description = "silver and wilted petals"
	metabolization_rate = 0.1

/// Applies a dose to the drinker's infection
/datum/reagent/black_briar_cure/on_mob_life(mob/living/carbon/drinker)
	// TODO (PR 2): spend one dose and call receive_cure_dose() on get_briar_root()
	return ..()

/// Finished cure
/obj/item/reagent_containers/glass/bottle/alchemical/black_briar_cure
	list_reagents = list(/datum/reagent/black_briar_cure = 30)

// TODO (PR 2): add the recipe to code/modules/roguetown/roguecrafting/alchemy.dm once the cure works, because the
// recipe books list every alchemy recipe. Expert alchemy (craftdiff = 4): 1 trimmed rosa, 1 silver dust, 1 viscera, 1 alchemical bottle.
