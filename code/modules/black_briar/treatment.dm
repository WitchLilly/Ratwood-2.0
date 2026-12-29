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
	if(!thorny || !istype(tool, /obj/item/rogueweapon/huntingknife))
		return ..()
	user.visible_message(span_notice("[user] starts trimming the thorns off [src]."), span_notice("I start trimming the thorns off [src]."))
	if(!do_after(user, BRIAR_TRIM_TIME, target = src))
		return TRUE
	var/obj/item/black_briar_rosa/trimmed/trimmed_rosa = new(drop_location())
	var/was_held = user.is_holding(src)
	to_chat(user, span_notice("I cut away the last of the thorns."))
	qdel(src)
	if(was_held)
		user.put_in_hands(trimmed_rosa)
	return TRUE

/// Safe to handle, and the key ingredient of the cure
/obj/item/black_briar_rosa/trimmed
	name = "trimmed black briar rosa"
	desc = "A pale rosa edged in blood red. The thorns have been cut away."
	thorny = FALSE

/// The only thing that ends an infection
/datum/reagent/black_briar_cure
	name = "Briar-Cure"
	description = "A dark draught of cold iron that withers the Black Briar at its root."
	color = "#8d7f9c"
	taste_description = "cold iron and wilted petals"
	metabolization_rate = 1
	self_consuming = TRUE // Still works on a failing liver

/// Warns an infected drinker that one swig is not enough
/datum/reagent/black_briar_cure/on_mob_metabolize(mob/living/drinker)
	. = ..()
	if(volume < BRIAR_CURE_DOSE && get_briar_root(drinker))
		to_chat(drinker, span_notice("The draught burns at something in my chest. I need to drink the whole vial."))

/// Builds up in an infected drinker until there is a whole dose, then spends it. Anyone else just passes it.
/datum/reagent/black_briar_cure/on_mob_life(mob/living/carbon/drinker)
	var/datum/wound/black_briar/chest/root = get_briar_root(drinker)
	if(!root)
		return ..()
	if(round(volume, 0.1) < BRIAR_CURE_DOSE)
		return
	holder.remove_reagent(type, BRIAR_CURE_DOSE)
	root.receive_cure_dose()

/// Finished cure, enough for one dose
/obj/item/reagent_containers/glass/bottle/alchemical/black_briar_cure
	list_reagents = list(/datum/reagent/black_briar_cure = BRIAR_CURE_DOSE)
